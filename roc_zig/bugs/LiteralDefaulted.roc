# Spurious "literal defaulted" warning on fields bound by record destructuring.
#
# Roc: nightly-2026-11-04-2622062
# Run: roc check LiteralDefaulted.roc
#
# Expected: no warnings. `l` and `w` are U64 from the annotation, so the
# literal `2` in `(2 * l).min(...)` should be inferred as U64.
#
# Actual: `destructured` gets a "literal defaulted" warning on both `2`s.
# The warning text even names the correct type ("given the default type U64";
# with U8 in the annotation it says U8), so inference works and only the
# warning is wrong.
#
# It needs both: a field bound by destructuring the record, and a method call
# on an expression that starts with the literal. Each control below changes one
# thing and has no warning.

LiteralDefaulted :: [].{
	# Warns on both `2`s
	destructured : { l : U64, w : U64 } -> U64
	destructured = |{ l, w }| (2 * l).min(2 * w)

	# Warns too: destructuring in a statement instead of the argument
	destructured_stmt : { l : U64, w : U64 } -> U64
	destructured_stmt = |r| {
		{ l, w } = r
		(2 * l).min(2 * w)
	}

	# No warning: field access instead of destructuring
	field_access : { l : U64, w : U64 } -> U64
	field_access = |r| (2 * r.l).min(2 * r.w)

	# No warning: plain arguments instead of a record
	plain_args : U64, U64 -> U64
	plain_args = |l, w| (2 * l).min(2 * w)

	# No warning: destructured, but no method call on the literal expression
	no_method : { l : U64, w : U64 } -> U64
	no_method = |{ l, w }| 2 * l + 2 * w

	# No warning: destructured, but the variable comes first
	variable_first : { l : U64, w : U64 } -> U64
	variable_first = |{ l, w }| (l * 2).min(w * 2)
}
