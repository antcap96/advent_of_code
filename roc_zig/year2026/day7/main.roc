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

Bytes : List(U8)

Point : (I64, I64)

Instruction := [
	At(I64, I64),
	From(I64, I64, Bytes),
	Between(Bytes, Bytes),
].{
	is_eq : _

	minus_parser = Parser.const(|_| Minus).keep(String.string("-"))
	plus_parser = Parser.const(|_| Plus).keep(String.string("+"))
	sign_parser = Parser.one_of([minus_parser, plus_parser])

	name_parser = Parser.chomp_while(|c| c != ' ')

	signed_number_parser = Parser.const(
		|sign| |num| match sign {
			Plus => num.to_i64_wrap()
			Minus => -num.to_i64_wrap()
		},
	).keep(sign_parser).keep(String.digits)

	at_parser = Parser.const(|x| |y| At(x.to_i64_wrap(), y.to_i64_wrap()))
		.skip(String.string("at "))
		.keep(String.digits)
		.skip(String.string(","))
		.keep(String.digits)

	from_parser = Parser.const(|x| |y| |name| From(x, y, name))
		.keep(signed_number_parser)
		.skip(String.string(","))
		.keep(signed_number_parser)
		.skip(String.string(" from "))
		.keep(name_parser)

	between_parser = Parser.const(|a| |b| Between(a, b))
		.skip(String.string("between "))
		.keep(name_parser)
		.skip(String.string(" and "))
		.keep(name_parser)

	instruction_parser : Parser(_, Instruction)
	instruction_parser = Parser.one_of([at_parser, from_parser, between_parser])

	line_parser = Parser.const(|name| |instruction| (name, instruction))
		.keep(name_parser)
		.skip(String.string(" is "))
		.keep(instruction_parser)

	parse_line = |line| String.parse_str(line_parser, line)
}

Data : List((Bytes, Instruction))

parse : Str -> Try(Data, _)
parse = |input| {
	input.trim_end().split_on("\n").map_try(Instruction.parse_line)
}

find = |var $cache, data, elem| {
	instruction = data.get(elem) ?? crash "elem (${Str.from_utf8_lossy(elem)}) must be present in data"
	match instruction {
		At(x, y) => $cache.insert(elem, (x, y))
		From(dx, dy, other) => {
			$cache = at($cache, data, other)
			(x, y) = $cache.get(other) ?? crash "maybe here"
			$cache.insert(elem, (x + dx, y + dy))
		}
		Between(a, b) => {
			$cache = at($cache, data, a)
			(x1, y1) = $cache.get(a) ?? crash "maybe here"
			$cache = at($cache, data, b)
			(x2, y2) = $cache.get(b) ?? crash "maybe here"
			$cache.insert(elem, ((x1 + x2) / 2, (y1 + y2) / 2))
		}
	}
}

at : Dict(Bytes, Point), Dict(Bytes, Instruction), Bytes -> Dict(Bytes, Point)
at = |cache, data, elem| {
	if cache.contains(elem) {
		cache
	} else {
		find(cache, data, elem)
	}
}

answer1 : Data -> Try((I64, I64), _)
answer1 = |data| {
	dict = Dict.from_list(data)
	shovel = "SHOVEL".to_utf8()

	at(Dict.empty(), dict, shovel).get(shovel)
}

Instruction2 : [
	At(I64, I64),
	From(I64, I64, Bytes),
	Between(Bytes, Bytes),
	Before(Bytes, Bytes),
	After(Bytes, Bytes),
]

all_instructions : Data -> Dict(Bytes, List(Instruction2))
all_instructions = |data| {
	append_to_list : Dict(a, List(b)), a, b -> Dict(a, List(b)) where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	append_to_list = |dict, elem, item| {
		dict.update(
			elem,
			|maybe| match maybe {
				Err(Missing) => Ok([item])
				Ok(list) => Ok(list.append(item))
			},
		)
	}
	$output : Dict(Bytes, List(Instruction2))
	var $output = Dict.empty()
	for (from, instruction) in data {
		match instruction {
			At(x, y) => {
				$output = $output |> append_to_list(from, At(x, y))
			}
			From(dx, dy, to) => {
				$output = $output
					|> append_to_list(from, From(dx, dy, to))
					|> append_to_list(to, From(-dx, -dy, from))
			}
			Between(a, b) => {
				$output = $output
					|> append_to_list(from, Between(a, b))
					|> append_to_list(a, Before(from, b))
					|> append_to_list(b, After(a, from))
			}
		}
	}

	$output
}

answer2 : Data -> Try((I64, I64), _)
answer2 = |data| {
	# WIP: not working, need to reverse instructions and handle multiple entries somehow
	dict = Dict.from_list(data)
	target = "X".to_utf8()

	at(Dict.empty(), dict, target).get(target)
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 7 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests
Ok(test_data) = parse(
	\\A is at 10606,13707
	\\B is +17,-161 from A
	\\C is -91,+60 from D
	\\E is at 10379,13888
	\\G is +0,-0 from H
	\\SHOVEL is between F and C
	\\F is at 9960,13817
	\\D is between E and B
)

expect answer1(test_data) == Ok((10185, 13797))
