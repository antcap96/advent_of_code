app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

Colour :: [Red, Orange, Yellow, Green, Blue, Violet].{
	is_eq : _
	to_hash : _

	from_byte : U8 -> Try(Colour, _)
	from_byte = |x| {
		match x {
			'r' => Ok(Red)
			'o' => Ok(Orange)
			'y' => Ok(Yellow)
			'g' => Ok(Green)
			'b' => Ok(Blue)
			'v' => Ok(Violet)
			_ => Err(InvalidColour(x))
		}
	}

	num : Colour -> U64
	num = |colour| {
		match colour {
			Red => 6
			Orange => 1
			Yellow => 2
			Green => 3
			Blue => 4
			Violet => 5
		}
	}

	delta : Colour, Colour -> U64
	delta = |c1, c2| {
		n1 = c1.num()
		n2 = c2.num()
		if n2 > n1 {
			n2 - n1
		} else {
			6 - n1 + n2
		}
	}
}

Data : List(Colour)

travel : Colour, List(Colour) -> U64
travel = |start, lst| {
	lst.fold(
		{ at: start, traveled: 0 },
		|{ at, traveled }, colour| {
			{ at: colour, traveled: traveled + at.delta(colour) }
		},
	).traveled
}

parse : Str -> Try(Data, _)
parse = |input| {
	input.trim_end().to_utf8().map_try(Colour.from_byte)
}

answer1 : Data -> U64
answer1 = |data| {
	travel(Red, data)
}

answer2 : Data -> U64
answer2 = |data| {
	data.len() * 6 - data.map(|c| 6 - c.num()).max().ok_or(0)
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 2 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests

Ok(test1) = parse("roygbv")

Ok(test2) = parse("vbgyor")

Ok(test3) = parse("vvvvvv")

expect Colour.delta(Red, Orange) == 1
expect Colour.delta(Red, Red) == 6

expect answer1(test1) == 11
expect answer1(test2) == 30
expect answer1(test3) == 35

Ok(test4) = parse("vrvbvg")

Ok(test5) = parse("groovyyoyo")

Ok(test6) = parse("roygbvroygbvroygbv")

expect answer2(test4) == 33
expect answer2(test5) == 55
expect answer2(test6) == 103
