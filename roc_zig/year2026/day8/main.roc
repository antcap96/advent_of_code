app [main!] {
	aoc: "../../package/main.roc",
	parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/1.0.2/FrnJ4RGDKpQyoDyESNoBwFNviY4ZGbMVLnUjW9tvSRjk.tar.zst",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

Data : { seed : List(U8), start : U64, length : U64 }

parse : Str -> Try(Data, _)
parse = |input| {
	match input.trim_end().split_on("\n") {
		[seed_str, start_str, length_str] => {
			seed = seed_str.drop_prefix("Seed: ").to_utf8()
			start = (start_str.drop_prefix("Password start: ") |> U64.from_str)?
			length = (length_str.drop_prefix("Password length: ") |> U64.from_str)?
			Ok({ seed, start, length })
		}
		x => Err(IncorrectNumberOfLines({ got: x.len(), expected: 3 }))
	}
}

read_from : U64, U64 -> U64
read_from = |i, seed_length| {
	j = i - seed_length
	# Estimate the step from the sqrt
	sqrt_j = (j.to_f64() * 2).sqrt()
	close = sqrt_j.floor_to_u64_try() ?? crash "must fit"

	# This can be off by 1, so we check the 3 possible values it could be
	low = if (close + 1) * (close + 2) / 2 <= j {
		close + 1
	} else if (close) * (close + 1) / 2 <= j {
		close
	} else {
		close - 1
	}
	delta = low - (j - low * (low + 1) / 2)

	low + delta
}

recursive_read_from : U64, U64 -> U64
recursive_read_from = |var $i, seed_length| {
	while $i >= seed_length {
		$i = read_from($i, seed_length)
	}
	$i
}

get_password : Data -> Str
get_password = |{ seed, length, start }| {
	read = |i| {
		seed.get(recursive_read_from(i, seed.len())) ?? crash "recursive read result is always in 0..<seed.len()"
	}

	var $out = []
	for i in (start - 1)..<(start + length - 1) {
		$out = $out.append(read(i))
	}

	Str.from_utf8_lossy($out)
}

answer1 : Data -> Str
answer1 = |data| {
	get_password(data)
}

answer2 : Data -> Str
answer2 = |data| {
	get_password({ ..data, start: data.start + 100000000000000 })
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 8 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests
Ok(test_input) = parse(
	\\Seed: abcde
	\\Password start: 60
	\\Password length: 8
)

expect test_input.seed == "abcde".to_utf8()
expect test_input.start == 60
expect test_input.length == 8

expect read_from(5, 5) == 0
expect read_from(6, 5) == 2
expect read_from(7, 5) == 1
expect read_from(8, 5) == 4
expect read_from(9, 5) == 3
expect read_from(10, 5) == 2

expect answer1(test_input) == "dceacbed"
