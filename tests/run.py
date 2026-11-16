"""Run the addon behavior tests under the Lua 5.1 runtime used by WoW addons."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

root = Path(__file__).resolve().parents[1]
lua = LuaRuntime(unpack_returned_tuples=True)
lua.globals().ADDON_SOURCE = (root / "remove-quest-log-4-restedxp" / "RemoveQuestLog.lua").read_text(encoding="utf-8")
lua.execute((root / "tests" / "tracker.lua").read_text(encoding="utf-8"))
