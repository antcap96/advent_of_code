import pf.Path

Aoc :: [].{
	input_path! : { year : U64, day : U64 } => Try(Path, _)
	input_path! = |{ year, day }| {
		cwd : Path
		cwd = "."
		folders = cwd.canonicalize!()?.to_str()?.split_on("/")
		{ before, .. } = folders.split_last("advent_of_code")?
		new_path = Str.join_with(before, "/").concat("/advent_of_code/inputs/${year.to_str()}/day${day.to_str()}.txt")
		Ok(Path.utf8(new_path))
	}

	with_index : Iter(a) -> Iter((a, U64))
	with_index = |iter| {
		Iter.custom(
			{ idx: 0, current: iter },
			iter.len_if_known(),
			|{ idx, current }| {
				next = |iter2| {
					match iter2.next() {
						Done => Done
						Skip({ rest }) => next(rest)
						One({ item, rest }) => One({ item, rest })
					}
				}
				match next(current) {
					Done => Err(NoMore)
					One({ item, rest }) => Ok(((item, idx), { idx: idx + 1, current: rest }))
				}
			},
		)
	}
}

# NOTE: This test must live in a *consuming* module, not here. Exercising a
# polymorphic function from an `expect` in its own module pins its type
# variable to the concrete type used here (Str), which then breaks every
# other importer (e.g. year2020/day3 iterates List([Open, Tree])).
# expect {
# 	data = ["a", "b"]
# 	data.iter() |> Aoc.with_index |> List.from_iter == [("a", 0), ("b", 1)]
# }
