app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.26.0/GddgvsGjiNXrHFW6au5i5dUDbTs8FinQdrgE2Gqmw53t.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

Counter(a) :: Dict(a, U64).{
	empty : () -> Counter(a)
	empty = || Counter.(Dict.empty())

	from_list : List(a) -> Counter(a) where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	from_list = |lst| {
		lst.fold(Counter.empty(), Counter.add)
	}

	add : Counter(a), a -> Counter(a) where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	add = |Counter.(dict), elem| {
		Counter.(
			dict.update(
				elem,
				|possible_value| match possible_value {
					Err(Missing) => Ok(1)
					Ok(value) => Ok(value + 1)
				},
			),
		)
	}

	elements_by_frequency : Counter(a) -> List(a)
	elements_by_frequency = |Counter.(dict)| {
		dict.to_list().sort_by_reversed(|(_k, v)| v).map(|(k, _v)| k)
	}

	top3 : Counter(a) -> List(a) where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	top3 = |counter| {
		counter.elements_by_frequency().take_first(3)
	}

	bot3 : Counter(a) -> List(a) where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	bot3 = |counter| {
		counter.elements_by_frequency().take_last(3)
	}

	to_inspect = |Counter.(dict)| {
		"Counter(${Str.inspect(dict)})"
	}
}

Data : List(U64)

parse : Str -> Try(Data, _)
parse = |input| {
	input.trim_end().split_on("\n").map_try(|row| U64.from_str(row).map_err(|_| BadNum(row)))
}

answer1 : Data -> U64
answer1 = |data| {
	top3 = Counter.from_list(data).top3()
	top3.fold(1, |a, b| a * b)
}

answer2 : Data -> U64
answer2 = |data| {
	bot3 = Counter.from_list(data).bot3()
	bot3.fold(1, |a, b| a * b)
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 1 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests

test_input =
	\\57
	\\57
	\\55
	\\57
	\\76
	\\78
	\\57
	\\45
	\\43
	\\78
	\\43
	\\76
	\\43
	\\78
	\\57
	\\45
	\\57
	\\76
	\\43
	\\43
	\\76

Ok(test_data) = parse(test_input)

expect Counter.from_list(test_data).top3() == [57, 43, 76]
expect answer1(test_data) == 186276
