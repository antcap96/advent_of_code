app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

Paren := [Close, Open].{
	value : Paren -> I64
	value = |paren| {
		match paren {
			Open => 1
			Close => -1
		}
	}
}

parse : Str -> Try(List(Paren), _)
parse = |data| {
	data.trim_end().to_utf8().map_try(
		|b| {
			match b {
				'(' => Ok(Open)
				')' => Ok(Close)
				_ => Err(InvalidChar(b))
			}
		},
	)
}

answer1 : List(Paren) -> I64
answer1 = |data| {
	var $at = 0
	for c in data {
		$at = $at + c.value()
	}
	$at
}

answer2 : List(Paren) -> Try(U64, [BasementNotReached])
answer2 = |data| {
	target = -1
	var $at = 0
	var $idx = 0
	for c in data {
		$at = $at + c.value()
		$idx = $idx + 1
		if $at == target {
			return Ok($idx)
		}
	}
	Err(BasementNotReached)
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2015, day: 1 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${ans1.to_str()}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests

expect answer1(parse("(())")?) == 0
expect answer1(parse("()()")?) == 0
expect answer1(parse("))(((((")?) == 3
expect answer1(parse("())")?) == -1
expect answer1(parse("))(")?) == -1
expect answer1(parse(")))")?) == -3
expect answer1(parse(")())())")?) == -3

expect answer2(parse(")")?) == Ok(1)
expect answer2(parse("()())")?) == Ok(5)
expect answer2(parse("(")?) == Err(BasementNotReached)
