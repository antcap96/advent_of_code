app [main!] {
	aoc: "../../package/main.roc",
	parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/8.0.0/QPjv6NUUjYwRwr35Xfj1pjfTLRMre7ZnWq2zyQpxs7M.tar.zst",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.Path
import pf.Stdout
import parser.Parser
import aoc.Aoc

u64_unwrap = |str| U64.from_str(str) ?? crash "invalid state: '${str}'"

to_oct : U64 -> U64
to_oct = |var $num| {
	var $output = 0
	var $place = 1
	while $num > 0 {
		$output = $output + ($num % 8) * $place
		$place = $place * 10
		$num = $num / 8
	}
	$output
}

State : U64

Button := [
	Single(U64),
	Multiply(U64),
	Divide(U64),
	Replace(U64, U64),
	Oct,
	Bksp,
].{
	is_eq : _
	parser_single = Parser.const(|num| Single(num))
		.skip(Parser.Utf8.string("["))
		.keep(Parser.Utf8.digit({}))
		.skip(Parser.Utf8.string("]"))

	parser_multiply = Parser.const(|num| Multiply(num))
		.skip(Parser.Utf8.string("[*"))
		.keep(Parser.Utf8.digits({}))
		.skip(Parser.Utf8.string("]"))

	parser_divide = Parser.const(|num| Divide(num))
		.skip(Parser.Utf8.string("[/"))
		.keep(Parser.Utf8.digits({}))
		.skip(Parser.Utf8.string("]"))

	parser_replace = Parser.const(|left| |right| Replace(left, right))
		.skip(Parser.Utf8.string("["))
		.keep(Parser.Utf8.digit({}))
		.skip(Parser.Utf8.string("->"))
		.keep(Parser.Utf8.digit({}))
		.skip(Parser.Utf8.string("]"))

	parser_oct = Parser.const(Oct).skip(Parser.Utf8.string("[oct]"))

	parser_bksp = Parser.const(Bksp).skip(Parser.Utf8.string("[bksp]"))

	parser_button : Parser(_, Button, _)
	parser_button = Parser.one_of([parser_single, parser_multiply, parser_divide, parser_replace, parser_oct, parser_bksp])

	from_str : Str -> Try(Button, _)
	from_str = |str| {
		Parser.parse_str(parser_button, str)
	}

	transform : Button, State -> State
	transform = |button, input| {
		match button {
			Single(d) => input * 10 + d
			Multiply(x) => input * x
			Divide(x) => input / x
			Replace(d1, d2) => input.to_str().replace_each(d1.to_str(), d2.to_str()) |> u64_unwrap
			Oct => input |> to_oct
			Bksp => input / 10
		}
	}
}

Data : List(Button)

parse : Str -> Try(Data, _)
parse = |input| {
	input.trim_end().split_on(" ").map_try(Button.from_str)
}

possible_numbers_1 : List(Button), U64, State, Set(State) -> Set(State)
possible_numbers_1 = |buttons, n, start, var $answers| {
	if n == 0 {
		return $answers
	}
	for button in buttons {
		next = button.transform(start)
		$answers = $answers.insert(next)
		$answers = possible_numbers_1(buttons, n - 1, next, $answers)
	}
	$answers
}

answer1 : Data -> U64
answer1 = |data| {
	possible_numbers_1(data, 3, 0, Set.single(0)).iter().sum()
}

possible_numbers_2 : List(Button), State, Set(State) -> Set(State)
possible_numbers_2 = |buttons, at, var $visited| {
	for button in buttons {
		next = button.transform(at)
		if next < 10000 and !$visited.contains(next) {
			$visited = $visited.insert(next)
			$visited = possible_numbers_2(buttons, next, $visited)
		}
	}
	$visited
}

answer2 : Data -> U64
answer2 = |data| {
	possible_numbers_2(data, 0, Set.single(0)).iter().sum()
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 5 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests
Ok(test_buttons) = parse("[9] [*9] [/2] [1->9] [oct] [bksp]")

expect test_buttons == [Single(9), Multiply(9), Divide(2), Replace(1, 9), Oct, Bksp]
expect answer1(test_buttons) == 4268
expect answer2(test_buttons) == 35332647
