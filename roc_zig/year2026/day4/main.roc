app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc
import aoc.Grid

Colour := [Red, Orange, Yellow, Green, Blue, Violet, Unknown].{
	is_eq : _

	from_byte : U8 -> Try(Colour, _)
	from_byte = |b| {
		match b {
			'r' => Ok(Red)
			'o' => Ok(Orange)
			'y' => Ok(Yellow)
			'g' => Ok(Green)
			'b' => Ok(Blue)
			'v' => Ok(Violet)
			'?' => Ok(Unknown)
			_ => Err(UnknownByte(b))
		}
	}
}

Data : List(List(Colour))

parse : Str -> Try(Data, _)
parse = |input| {
	input.trim_end().to_utf8().split_on('\n').map_try(|lst| lst.map_try(Colour.from_byte))
}

is_len_possible : List(Colour), U64 -> Bool
is_len_possible = |pattern, len| {
	for i in 0..<len {
		var $instruction = Unknown
		for elem in pattern.iter().drop_first(i).step_by(len) {
			match (elem, $instruction) {
				(Unknown, _) => {}
				(_, Unknown) => {
					$instruction = elem
				}
				(_, _) if elem == $instruction => {}
				_ => {
					return False
				}
			}
		}
	}
	True
}

min_length : List(Colour) -> U64
min_length = |row| {
	for i in 1..<U64.highest {
		if is_len_possible(row, i) {
			return i
		}
	}
	U64.highest
}

answer1 : Data -> U64
answer1 = |data| {
	data.map(min_length).sum()
}

answer2 : Data -> U64
answer2 = |data| {
	data.join() |> min_length
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 4 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests
Ok([input1]) = parse("o??v???y")
expect min_length(input1) == 5
Ok([input2]) = parse("??bg?v??")
expect min_length(input2) == 4
Ok([input3]) = parse("??b?????")
expect min_length(input3) == 1
Ok([input4]) = parse("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r")
expect min_length(input4) == 16
