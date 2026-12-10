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

	advance : Iter(a) -> Try({ item : a, rest : Iter(a) }, _)
	advance = |iter| {
		next = |iter2| {
			match iter2.next() {
				Done => Err(EmptyIter)
				Skip({ rest }) => next(rest)
				One({ item, rest }) => Ok({ item, rest })
			}
		}
		next(iter)
	}
}
