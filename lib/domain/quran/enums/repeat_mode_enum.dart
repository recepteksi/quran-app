/// What the repeater loops: nothing ([off], the reading stops at its end),
/// the current [ayah] (with a count: each ayah that many times, then the
/// next), a [range] of ayahs, or [all] of the chosen reading.
enum RepeatModeEnum { off, ayah, range, all }
