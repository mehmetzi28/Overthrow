params ["_i", "_s", "_e", "_c", "_p", "_sp"];

_this set [5, time];
_this set [6, (_p + [_i]) spawn _c];
