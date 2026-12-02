#!/usr/bin/env python3
"""Custom kitty tab bar: colours each tab by section, shows the session name.

kitty.conf:
  tab_bar_style  custom
  tab_bar_filter session:~ or session:^$

To add a section: add ONE Section(...) entry to SECTIONS below.
"""

from collections.abc import Callable
from dataclasses import dataclass
from functools import lru_cache
import os
from time import monotonic
from typing import Any

from kitty.fast_data_types import Screen, add_timer, get_boss, get_options, wcswidth
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, color_as_int

Matcher = Callable[[list[str]], bool]


@dataclass(frozen=True)
class Section:
    key: str
    bg: int  # background of inactive tabs (muted)
    active: int  # background of the active tab
    matcher: Matcher = lambda haystacks: False


def _has_any(*needles: str) -> Matcher:
    return lambda haystacks: any(n in h for h in haystacks for n in needles)


SECTIONS: tuple[Section, ...] = (
    Section("agent", 0x5E4434, 0x82AAD0, _has_any("copilot")),
    Section("k8s", 0x30495F, 0x82AAD0, _has_any("k9s")),
    Section("ssh", 0x334F3D, 0x82AAD0, _has_any("ssh ")),
)
DEFAULT_SECTION = Section("regular", 0x414753, 0x82AAD0)
URGENT_BG = 0x7A2E2E
FG = 0xC8CCD4  # inactive tab text
ACTIVE_FG = 0x1E2A2E  # active tab text (dark, for contrast on light cyan)
SEPARATOR_FG = 0x6272A4
TAB_SEPARATOR = " "

SHOW_SESSION_NAME = True
SESSION_COLOR = 0xD7BAFF
SESSION_BG = 0x6E4FA3

# Alerts (finished commands, bells) in tabs of other sessions, shown on the right
XSESSION_BG = URGENT_BG
XSESSION_FG = 0xF2EFE8

REFRESH_INTERVAL = 1.0  # seconds; redraw so foreground process changes show up


# --------------------------------------------------------------------------
# Classification
# --------------------------------------------------------------------------

try:
    from kitty.child import cmdline_of_pid, process_group_map
except Exception:  # pragma: no cover
    cmdline_of_pid = process_group_map = None

# Process group map is read once per tab bar redraw (see draw_tab), not per tab.
_pgroups: dict[int, list[int]] = {}
# Cross-session alerts, computed once per tab bar redraw (see draw_tab).
_alerts: list[Any] = []
_alerts_width_cached = 0
_redraw_key: Any = None
_sections: dict[int, "Section"] = {}  # tab id -> section, for the current redraw


def _foreground_cmdlines(window: Any) -> list[str]:
    # Every process in the foreground group (a wrapper script may lead the
    # group, e.g. `k9s` started from a shell function or script). Skips the
    # per-process cwd lookup that makes child.foreground_processes slow.
    try:
        pgrp = os.tcgetpgrp(window.child.child_fd)
        if pgrp <= 0 or cmdline_of_pid is None:
            return []
    except Exception:
        return []
    out = []
    for pid in _pgroups.get(pgrp) or (pgrp,):
        try:
            out.append(" ".join(cmdline_of_pid(pid)))
        except Exception:
            pass
    return out


def _classify(tab: TabBarData) -> Section:
    haystacks = [tab.title]
    boss = get_boss()
    if boss is not None:
        t = boss.tab_for_id(tab.tab_id)
        if t is not None and t.active_window is not None:
            haystacks += _foreground_cmdlines(t.active_window)
    for section in SECTIONS:
        if section.matcher(haystacks):
            return section
    return DEFAULT_SECTION


@lru_cache(maxsize=512)
def _truncate(text: str, max_width: int) -> str:
    if max_width <= 0:
        return ""
    if wcswidth(text) <= max_width:
        return text
    out, width = [], 0
    for ch in text:
        w = max(0, wcswidth(ch))
        if width + w > max_width - 1:
            break
        out.append(ch)
        width += w
    return "".join(out) + "…"


# --------------------------------------------------------------------------
# Sessions
# --------------------------------------------------------------------------

# Most recently used sessions, newest first, one per line (read by
# scripts/session.sh to sort its picker). Written only when the session changes.
SESSION_MRU_FILE = os.path.join(
    os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"),
    "kitty",
    "session-mru",
)
SESSION_MRU_MAX = 100


def _record_session_use(name: str) -> None:
    try:
        with open(SESSION_MRU_FILE) as f:
            names = [n for n in f.read().splitlines() if n and n != name]
    except OSError:
        names = []
    try:
        os.makedirs(os.path.dirname(SESSION_MRU_FILE), exist_ok=True)
        tmp = f"{SESSION_MRU_FILE}.{os.getpid()}.tmp"
        with open(tmp, "w") as f:
            f.write("\n".join([name, *names][:SESSION_MRU_MAX]) + "\n")
        os.replace(tmp, SESSION_MRU_FILE)
    except OSError:
        pass


def _tab_session_name(tab: TabBarData) -> str:
    """Session of the tab being drawn (its own, or that of one of its windows)."""
    try:
        boss = get_boss()
        t = boss.tab_for_id(tab.tab_id) if boss is not None else None
        if t is not None:
            if t.created_in_session_name:
                return t.created_in_session_name
            for w in t:
                n = w.created_in_session_name or getattr(w, "effective_session_name", "")
                if n:
                    return n
    except Exception:
        pass
    return ""


def _current_session_name(tab: TabBarData) -> str:
    """Active session, or (like tab_bar_filter) the most recent one."""
    name = _session_name_from_boss(tab)
    return name or _tab_session_name(tab)


def _session_name_from_boss(tab: TabBarData) -> str:
    try:
        from kitty.session import append_to_session_history, most_recent_session

        boss = get_boss()
        name = getattr(boss, "active_session", "") if boss is not None else ""
        # Keep kitty's session history in sync with the focused window, so
        # `session:~` does not mix tabs of two sessions after jumping between
        # them by other means than goto_session (tab pickers, goto_tab, ...).
        if name and name != most_recent_session():
            append_to_session_history(name)
        name = name or most_recent_session()
        if name and name != _XS.get("mru_last"):
            _XS["mru_last"] = name
            _record_session_use(name)
        return name
    except Exception:
        return ""


# kitty's `goto_tab -1` walks a global history ignoring tab_bar_filter, so it
# can jump into another session. Restrict it to the tabs shown in the bar.
try:
    from kitty.tabs import TabManager as _TabManager

    _orig_goto_tab = _TabManager.goto_tab

    def _goto_tab_in_session(self: Any, tab_num: int) -> None:
        if tab_num >= 0 or not get_options().tab_bar_filter:
            return _orig_goto_tab(self, tab_num)
        visible = {t.id for t in self.tabs_to_be_shown_in_tab_bar}
        at = self.active_tab
        candidates: list[int] = []
        for tid in reversed(self.active_tab_history):
            if (
                tid in visible
                and tid not in candidates
                and (at is None or tid != at.id)
            ):
                candidates.append(tid)
        if candidates:
            tab = self.tab_for_id(candidates[min(-tab_num, len(candidates)) - 1])
            if tab is not None:
                self.set_active_tab(tab)

    _TabManager.goto_tab = _goto_tab_in_session  # type: ignore[method-assign]

except Exception:
    pass


# Tabs created without a session (new_tab, `launch --type=tab`, scripts)
# match `session:^$` and would show up in every session. Adopt them into the
# session that is active (or most recent) when they are created.
def _session_for_new_tab() -> str:
    try:
        from kitty.session import most_recent_session

        boss = get_boss()
        return (
            getattr(boss, "active_session", "") if boss else ""
        ) or most_recent_session()
    except Exception:
        return ""


try:
    import kitty.launch as _launch

    _orig_tab_for_window = _launch.tab_for_window

    def _tab_for_window(
        boss: Any, opts: Any, target_tab: Any, next_to: Any, add_to_session: str
    ) -> Any:
        if not add_to_session and getattr(opts, "type", "") in ("tab", "os-window"):
            add_to_session = _session_for_new_tab()
        return _orig_tab_for_window(boss, opts, target_tab, next_to, add_to_session)

    _launch.tab_for_window = _tab_for_window
except Exception:
    pass

try:
    _orig_new_tab = _TabManager.new_tab

    def _new_tab_in_session(self: Any, *args: Any, **kwargs: Any) -> Any:
        session = _session_for_new_tab()
        tab = _orig_new_tab(self, *args, **kwargs)
        try:
            if session and tab is not None and not tab.created_in_session_name:
                tab.created_in_session_name = session
                for w in tab:
                    w.created_in_session_name = w.created_in_session_name or session
        except Exception:
            pass
        return tab

    _TabManager.new_tab = _new_tab_in_session  # type: ignore[method-assign]
except Exception:
    pass


# --------------------------------------------------------------------------
# Cross-session alerts
# --------------------------------------------------------------------------
# kitty runs this file more than once (runpy), so state shared with the mouse
# patch and the cross_session.py kitten lives on a stable module.
import kitty.tab_bar as _ktb

_XS: dict[str, Any] = _ktb.__dict__.setdefault(
    "_xsession_state",
    {
        "first_seen": {},  # window id -> monotonic time the alert was first seen
        "extents": {},  # os_window_id -> [(x_start, x_end, window_id)]
    },
)


@dataclass(frozen=True)
class Alert:
    session: str
    tab_num: int
    window_id: int
    seen: float

    @property
    def label(self) -> str:
        return f" {self.tab_num}: {_truncate(self.session, 12)} "


def _cross_session_alerts() -> list[Alert]:
    """Tabs of other sessions that have a window needing attention."""
    boss = get_boss()
    if boss is None:
        return []
    current = _session_for_new_tab()
    first_seen: dict[int, float] = _XS["first_seen"]
    alive: set[int] = set()
    alerts: list[Alert] = []
    for tm in boss.all_tab_managers:
        # Numbered as in that session's tab bar: its tabs plus session-less
        # ones (which tab_bar_filter shows everywhere)
        counts: dict[str, int] = {}
        sessionless = 0
        for tab in tm.tabs:
            name = tab.created_in_session_name
            if not name:
                sessionless += 1
                continue
            counts[name] = counts.get(name, 0) + 1
            if name == current:
                continue
            best = None
            for w in tab:
                if w.needs_attention:
                    alive.add(w.id)
                    seen = first_seen.setdefault(w.id, monotonic())
                    if best is None or seen > best[1]:
                        best = (w.id, seen)
            if best is not None:
                alerts.append(Alert(name, counts[name] + sessionless, best[0], best[1]))
    for wid in tuple(first_seen):
        if wid not in alive:
            del first_seen[wid]
    alerts.sort(key=lambda a: (a.session, a.tab_num))
    return alerts


def _jump_to_window(window_id: int) -> bool:
    from kitty.session import append_to_session_history

    boss = get_boss()
    w = boss.window_id_map.get(window_id) if boss is not None else None
    if w is None:
        return False
    session = w.effective_session_name
    if session:
        append_to_session_history(session)
    boss.set_active_window(w, switch_os_window_if_needed=True)
    for tm in boss.all_tab_managers:
        tm.mark_tab_bar_dirty()
    return True


def _jump_to_alert(tab_num: int) -> bool:
    """Jump to the most recent alert in another session's tab number tab_num."""
    matches = [a for a in _cross_session_alerts() if a.tab_num == tab_num]
    if not matches:
        return False
    return _jump_to_window(max(matches, key=lambda a: a.seen).window_id)


_XS["jump"] = _jump_to_alert


try:
    from kitty.fast_data_types import GLFW_MOUSE_BUTTON_LEFT, GLFW_RELEASE

    if not getattr(_TabManager.handle_tab_bar_mouse, "_xsession", False):
        _orig_tab_bar_mouse = _TabManager.handle_tab_bar_mouse

        def _tab_bar_mouse(
            self: Any, x: float, y: float, button: int, modifiers: int, action: int
        ) -> None:
            if button != -1:
                try:
                    tb = self.tab_bar
                    g = tb.window_geometry
                    if g.left <= x < g.right and g.top <= y < g.bottom:
                        cx = (int(x) - g.left) // tb.cell_width
                        for start, end, wid in _XS["extents"].get(
                            self.os_window_id, ()
                        ):
                            if start <= cx < end:
                                if (
                                    button == GLFW_MOUSE_BUTTON_LEFT
                                    and action == GLFW_RELEASE
                                ):
                                    _jump_to_window(wid)
                                return
                except Exception:
                    pass
            return _orig_tab_bar_mouse(self, x, y, button, modifiers, action)

        _tab_bar_mouse._xsession = True  # type: ignore[attr-defined]
        _TabManager.handle_tab_bar_mouse = _tab_bar_mouse  # type: ignore[method-assign]
except Exception:
    pass


def _alerts_width(alerts: list[Alert]) -> int:
    if not alerts:
        return 0
    return (
        sum(wcswidth(a.label) for a in alerts) + len(alerts) - 1 + 1
    )  # gaps + trailing cell


def _draw_alerts(screen: Screen, alerts: list[Alert], os_window_id: int) -> None:
    cur = screen.cursor
    bar_bg = cur.bg
    extents = []
    cur.x = max(0, screen.columns - _alerts_width(alerts))
    for i, a in enumerate(alerts):
        if i:
            cur.bg = bar_bg
            screen.draw(" ")
        start = cur.x
        cur.bg, cur.fg, cur.bold = as_rgb(XSESSION_BG), as_rgb(XSESSION_FG), True
        screen.draw(a.label)
        extents.append((start, cur.x, a.window_id))
    cur.bg, cur.bold = bar_bg, False
    _XS["extents"][os_window_id] = extents


# --------------------------------------------------------------------------
# Periodic refresh (foreground process changes don't trigger a redraw)
# --------------------------------------------------------------------------


def _redraw_all_tab_bars(timer_id: int = 0) -> None:
    boss = get_boss()
    if boss is not None:
        for tm in boss.all_tab_managers:
            tm.mark_tab_bar_dirty()


if not globals().get("_timer_started"):
    _timer_started = True
    try:
        add_timer(_redraw_all_tab_bars, REFRESH_INTERVAL, True)
    except Exception:
        pass


# --------------------------------------------------------------------------
# Renderer
# --------------------------------------------------------------------------


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_title_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    global _pgroups, _alerts, _alerts_width_cached, _redraw_key
    bar_bg = as_rgb(color_as_int(draw_data.default_bg))
    cur = screen.cursor
    cur.italic = False

    # kitty draws every tab 2-3 times per redraw (layout passes, then the
    # real one), all with the same fresh ExtraData: gather state once per redraw.
    if index == 1 and _redraw_key is not extra_data:
        _redraw_key = extra_data
        if process_group_map is not None:
            try:
                _pgroups = process_group_map()
            except Exception:
                _pgroups = {}
        try:
            _alerts = _cross_session_alerts()
        except Exception:
            _alerts = []
        _alerts_width_cached = _alerts_width(_alerts)
        _sections.clear()
    alerts_start = screen.columns - _alerts_width_cached

    if index == 1 and SHOW_SESSION_NAME:
        name = _current_session_name(tab)
        if name:
            cur.bg, cur.fg, cur.bold = as_rgb(SESSION_BG), as_rgb(SESSION_COLOR), True
            screen.draw(f" {_truncate(name, 20)} ")
            cur.bg, cur.bold = bar_bg, False
            screen.draw(" ")

    if index > 1:
        cur.bg, cur.fg, cur.bold = bar_bg, as_rgb(SEPARATOR_FG), False
        screen.draw(TAB_SEPARATOR)

    section = _sections.get(tab.tab_id)
    if section is None:
        section = _sections[tab.tab_id] = _classify(tab)
    urgent = tab.needs_attention
    prefix = f"{index}: "
    room = min(max_title_length, alerts_start - screen.cursor.x - 2) - len(prefix)
    limit = int(getattr(get_options(), "tab_title_max_length", 0) or 0)
    if limit > 0:
        room = min(room, limit)
    title = _truncate(tab.title, max(1, room))

    if urgent:
        cur.bg = as_rgb(URGENT_BG)
    else:
        cur.bg = as_rgb(section.active if tab.is_active else section.bg)
    cur.fg = as_rgb(ACTIVE_FG if tab.is_active else FG)
    cur.bold = tab.is_active or urgent
    screen.draw(f" {prefix}{title} ")

    cur.bg, cur.bold = bar_bg, False
    end = screen.cursor.x
    if is_last and not getattr(extra_data, "for_layout", False):
        boss = get_boss()
        t = boss.tab_for_id(tab.tab_id) if boss is not None else None
        if t is not None:
            if _alerts:
                _draw_alerts(screen, _alerts, t.os_window_id)
            else:
                _XS["extents"].pop(t.os_window_id, None)
    return end
