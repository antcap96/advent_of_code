app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

Direction := [Up, Down, Left, Right].{
	from_byte : U8 -> Try(Direction, [InvalidChar(U8)])
	from_byte = |c| {
		match c {
			'^' => Ok(Up)
			'>' => Ok(Right)
			'<' => Ok(Left)
			'v' => Ok(Down)
			_ => Err(InvalidChar(c))
		}
	}

	move : Direction, { x : I64, y : I64 } -> { x : I64, y : I64 }
	move = |d, { x, y }| {
		match d {
			Up => { x, y: y + 1 }
			Down => { x, y: y - 1 }
			Left => { x: x - 1, y }
			Right => { x: x + 1, y }
		}
	}
}

parse : Str -> Try(List(Direction), _)
parse = |data| {
	data.trim_end().to_utf8().map_try(Direction.from_byte)
}

visitors : List(Direction), U64 -> U64
visitors = |data, n| {
	var $visited = Set.empty()
	var $visitors = List.repeat({ x: 0, y: 0 }, n)
	$visited = $visited.insert({ x: 0, y: 0 })
	var $idx = 0
	for d in data {
		$visitors = $visitors.update($idx, |at| d.move(at)) ?? crash "impossible"
		next = $visitors.get($idx) ?? crash "impossible"
		$visited = $visited.insert(next)
		$idx = ($idx + 1) % n
	}
	$visited.len()
}

answer1 : List(Direction) -> U64
answer1 = |data| visitors(data, 1)

answer2 : List(Direction) -> U64
answer2 = |data| visitors(data, 2)

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2015, day: 3 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${ans1.to_str()}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${ans2.to_str()}")?
	Ok({})
}

# Tests

expect answer1(parse(">")?) == 2
expect answer1(parse("^>v<")?) == 4
expect answer1(parse("^v^v^v^v^v")?) == 2

expect answer2(parse("^v")?) == 3
expect answer2(parse("^>v<")?) == 3
expect answer2(parse("^v^v^v^v^v")?) == 11
