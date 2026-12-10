app [main!] {
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/1.0.2/FrnJ4RGDKpQyoDyESNoBwFNviY4ZGbMVLnUjW9tvSRjk.tar.zst",
}

import pf.Stdout
import parser.Parser
import parser.String
import "../../../inputs/2020/day7.txt" as input : Str

Content : { amount : U64, bag : Str }

Rule : { bag : Str, content : [Contains(List(Content)), Empty] }

Data : Dict(Str, [Contains(List(Content)), Empty])

pair_word_parser : Parser(_, Str)
pair_word_parser = Parser.build_primitive_parser(
	|var $s| {
		($s, w1) = match List.split_first($s, ' ') {
			Ok({ after, before }) => {
				(after, before)
			}
			Err(_) => {
				return Err(ParsingFailure("Missing first space"))
			}
		}
		($s, w2) = match List.split_first($s, ' ') {
			Ok({ after, before }) => {
				(after, before)
			}
			Err(_) => {
				return Err(ParsingFailure("Missing second space"))
			}
		}
		Ok({ val: Str.from_utf8_lossy(List.join([w1, [' '], w2])), input: $s })
	},
)

bag_amount_parser : Parser(_, Content)
bag_amount_parser = {
	Parser.const(|amount| |bag| { amount, bag })
		.keep(String.digits)
		.skip(String.string(" "))
		.keep(pair_word_parser)
		.skip(Parser.one_of([String.string("bags"), String.string("bag")]))
}

line_parser : Parser(_, Rule)
line_parser = {
	Parser.const(|bag| |content| { bag, content })
		.keep(pair_word_parser)
		.skip(String.string("bags contain "))
		.keep(
			Parser.one_of([
				Parser.const(|x| Contains(x)).keep(Parser.sep_by1(bag_amount_parser, String.string(", "))),
				Parser.const(Empty).skip(String.string("no other bags")),
			]),
		)
		.skip(String.string("."))
}

parse_input = |source| {
	source.trim_end()
		.split_on("\n")
		.map_try(|line| String.parse_str(line_parser, line))
		.map_ok(|lst| Dict.from_list(lst.map(|{ bag, content }| (bag, content))))
		.map_err(open_tag_union)
}

open_tag_union = |err| {
	match err {
		ParsingFailure(s) => ParsingFailure(s)
		ParsingIncomplete(s) => ParsingIncomplete(s)
	}
}

with_shiny_gold : Data, Str -> Bool
with_shiny_gold = |data, elem| {
	if elem == "shiny gold" {
		return True
	}
	contains_shiny_gold(data, elem)
}

contains_shiny_gold : Data, Str -> Bool
contains_shiny_gold = |data, elem| {
	contains = match data.get(elem) {
		Ok(x) => x
		Err(_) => {
			crash "key must be present"
		}
	}
	match contains {
		Empty => {
			return False
		}
		Contains(elements) => {
			for child in elements {
				if with_shiny_gold(data, child.bag) {
					return True
				}
			}
			False
		}
	}
}

calc_answer1 : Data -> U64
calc_answer1 = |data| {
	data.keep_if(|(k, _v)| contains_shiny_gold(data, k)).len()
}

count_bags : Data, Str -> U64
count_bags = |data, bag| {
	contains = match data.get(bag) {
		Ok(x) => x
		Err(_) => {
			crash "key must be present"
		}
	}
	match contains {
		Empty => 1
		Contains(elements) => {
			elements.map(
				|{ amount, bag: child }| {
					amount * count_bags(data, child)
				},
			).sum() + 1
		}
	}

}

calc_answer2 = |data| {
	count_bags(data, "shiny gold") - 1
}

main! = |_args| {
	parsed = parse_input(input)?

	answer1 = calc_answer1(parsed)
	Stdout.line!("Answer1: ${Str.inspect(answer1)}")?

	answer2 = calc_answer2(parsed)
	Stdout.line!("Answer2: ${Str.inspect(answer2)}")?

	Ok({})
}

expect {
	result = String.parse_str(pair_word_parser, "asd asd ")
	result == Ok("asd asd")
}

expect {
	result = String.parse_str(line_parser, "light red bags contain 1 bright white bag, 2 muted yellow bags.")
	result == Ok({
		bag: "light red",
		content: Contains([
			{ amount: 1, bag: "bright white" },
			{ amount: 2, bag: "muted yellow" },
		]),
	})
}

expect {
	result = String.parse_str(line_parser, "light red bags contain no other bags.")
	result == Ok({ bag: "light red", content: Empty })
}
