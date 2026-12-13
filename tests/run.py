"""Run the Quiet Objectives behavior tests under Lua 5.1."""
from pathlib import Path

from lupa.lua51 import LuaRuntime

root = Path(__file__).resolve().parents[1]
source = root / "remove-quest-log-4-restedxp" / "RemoveQuestLog.lua"
lua = LuaRuntime(unpack_returned_tuples=True)
lua.globals().ADDON_SOURCE = source.read_text(encoding="utf-8")
lua.execute((root / "tests" / "tracker.lua").read_text(encoding="utf-8"))
