std = "luajit"

read_globals = {
    "love",
    "arg",
}

exclude_files = {
    "types/",
    ".agents/",
}

max_line_length = 120
unused_args = true
ignore = {
    -- Allow intentionally ignored `_`-prefixed parameters (e.g. `_x` in love.wheelmoved).
    "212/_.*",
}
