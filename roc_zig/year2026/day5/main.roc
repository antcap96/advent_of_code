app [main!] {
	aoc: "../../package/main.roc",
	parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/1.0.2/FrnJ4RGDKpQyoDyESNoBwFNviY4ZGbMVLnUjW9tvSRjk.tar.zst",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.Path
import pf.Stdout
import parser.Parser
import parser.String
import aoc.Aoc
import aoc.Grid

u64_unwrap = |str| U64.from_str(str) ?? crash "invalid state: '${str}'"

to_oct : _ -> Str
to_oct = |var $num| {
	if $num == 0 {
		return "0"
	}
	var $digits = []
	while $num > 0 {
		$digits = $digits.append($num % 8)
		$num = $num / 8
	}
	$digits.map(|d| d.to_str()).rev() |> Str.join_with("")
}

Button := [
	Single(U8),
	Multiply(U64),
	Divide(U64),
	Replace(U8, U8),
	Oct,
	Bksp,
].{
	is_eq : _
	parser_single = Parser.const(|num| Single(num.to_u8_wrap()))
		.skip(String.string("["))
		.keep(String.digit)
		.skip(String.string("]"))

	parser_multiply = Parser.const(|num| Multiply(num))
		.skip(String.string("[*"))
		.keep(String.digits)
		.skip(String.string("]"))

	parser_divide = Parser.const(|num| Divide(num))
		.skip(String.string("[/"))
		.keep(String.digits)
		.skip(String.string("]"))

	parser_replace = Parser.const(|left| |right| Replace(left.to_u8_wrap(), right.to_u8_wrap()))
		.skip(String.string("["))
		.keep(String.digit)
		.skip(String.string("->"))
		.keep(String.digit)
		.skip(String.string("]"))

	parser_oct = Parser.const(Oct).skip(String.string("[oct]"))

	parser_bksp = Parser.const(Bksp).skip(String.string("[bksp]"))

	parser_button : Parser(_, Button)
	parser_button = Parser.one_of([parser_single, parser_multiply, parser_divide, parser_replace, parser_oct, parser_bksp])

	from_str : Str -> Try(Button, _)
	from_str = |str| {
		String.parse_str(parser_button, str)
	}

	transform : Button, Str -> Str
	transform = |button, input| {
		match button {
			Single(d) => if input == "0" {
				d.to_str()
			} else input.concat(d.to_str())
			Multiply(x) => (u64_unwrap(input) * x).to_str()
			Divide(x) => (u64_unwrap(input) / x).to_str()
			Replace(d1, d2) => input.replace_each(d1.to_str(), d2.to_str())
			Oct => u64_unwrap(input) |> to_oct
			Bksp => {
				out = input.drop_last_bytes(1) ?? crash "invalid last byte"
				if out.is_empty() {
					"0"
				} else {
					out
				}
			}
		}
	}
}

Data : List(Button)

parse : Str -> Try(Data, _)
parse = |input| {
	input.trim_end().split_on(" ").map_try(Button.from_str)
}

possible_numbers_1 : List(Button), U64, Str -> Set(Str)
possible_numbers_1 = |buttons, n, start| {
	var $answers = Set.single(start)
	if n == 0 {
		return $answers
	}
	for button in buttons {
		next = button.transform(start)
		$answers = $answers.insert(next)
		$answers = $answers.union(possible_numbers_1(buttons, n - 1, next))
	}
	$answers
}

answer1 : Data -> U64
answer1 = |data| {
	possible_numbers_1(data, 3, "0").iter().map(u64_unwrap).sum()
}

possible_numbers_2 : List(Button), Str, Set(Str) -> Set(Str)
possible_numbers_2 = |buttons, at, var $visited| {
	for button in buttons {
		next = button.transform(at)
		if next.count_utf8_bytes() < 5 and !$visited.contains(next) {
			$visited = $visited.insert(next)
			$visited = possible_numbers_2(buttons, next, $visited)
		}
	}
	$visited
}

answer2 : Data -> U64
answer2 = |data| {
	possible_numbers_2(data, "0", Set.single("0")).iter().map(u64_unwrap).sum()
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
