"""Jump to a tab of another session that has a finished command / bell.

kitty.conf:
  map ctrl+cmd+1 kitten cross_session.py 1

The number is the tab number shown in the right side alert (e.g. "1: scratch").
If several sessions have an alert on that tab number, the most recent wins.
The logic lives in tab_bar.py, which shares it via kitty.tab_bar.
"""

from typing import Any

from kittens.tui.handler import result_handler


def main(args: list[str]) -> None:
    pass


@result_handler(no_ui=True)
def handle_result(args: list[str], answer: Any, target_window_id: int, boss: Any) -> None:
    import kitty.tab_bar as ktb

    try:
        tab_num = int(args[1])
    except (IndexError, ValueError):
        return
    jump = getattr(ktb, "_xsession_state", {}).get("jump")
    if jump is not None:
        jump(tab_num)
