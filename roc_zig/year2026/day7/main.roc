app [main!] {
	aoc: "../../package/main.roc",
	parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/8.0.0/QPjv6NUUjYwRwr35Xfj1pjfTLRMre7ZnWq2zyQpxs7M.tar.zst",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.Path
import pf.Stdout
import parser.Parser
import aoc.Aoc

Bytes : List(U8)

Point : (I64, I64)

Instruction := [
	At(I64, I64),
	From(I64, I64, Bytes),
	Between(Bytes, Bytes),
].{
	is_eq : _
	to_hash : _

	minus_parser = Parser.const(|_| Minus).keep(Parser.Utf8.string("-"))
	plus_parser = Parser.const(|_| Plus).keep(Parser.Utf8.string("+"))
	sign_parser = Parser.one_of([minus_parser, plus_parser])

	name_parser = Parser.chomp_while(|c| c != ' ')

	signed_number_parser = Parser.const(
		|sign| |num| match sign {
			Plus => num.to_i64_wrap()
			Minus => -num.to_i64_wrap()
		},
	).keep(sign_parser).keep(Parser.Utf8.digits({}))

	at_parser = Parser.const(|x| |y| At(x.to_i64_wrap(), y.to_i64_wrap()))
		.skip(Parser.Utf8.string("at "))
		.keep(Parser.Utf8.digits({}))
		.skip(Parser.Utf8.string(","))
		.keep(Parser.Utf8.digits({}))

	from_parser = Parser.const(|x| |y| |name| From(x, y, name))
		.keep(signed_number_parser)
		.skip(Parser.Utf8.string(","))
		.keep(signed_number_parser)
		.skip(Parser.Utf8.string(" from "))
		.keep(name_parser)

	between_parser = Parser.const(|a| |b| Between(a, b))
		.skip(Parser.Utf8.string("between "))
		.keep(name_parser)
		.skip(Parser.Utf8.string(" and "))
		.keep(name_parser)

	instruction_parser : Parser(_, Instruction, _)
	instruction_parser = Parser.one_of([at_parser, from_parser, between_parser])

	line_parser = Parser.const(|name| |instruction| (name, instruction))
		.keep(name_parser)
		.skip(Parser.Utf8.string(" is "))
		.keep(instruction_parser)

	parse_line = |line| Parser.parse_str(line_parser, line)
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
			$cache = at_($cache, data, other)
			(x, y) = $cache.get(other) ?? crash "maybe here"
			$cache.insert(elem, (x + dx, y + dy))
		}
		Between(a, b) => {
			$cache = at_($cache, data, a)
			(x1, y1) = $cache.get(a) ?? crash "maybe here"
			$cache = at_($cache, data, b)
			(x2, y2) = $cache.get(b) ?? crash "maybe here"
			$cache.insert(elem, ((x1 + x2) / 2, (y1 + y2) / 2))
		}
	}
}

at_ : Dict(Bytes, Point), Dict(Bytes, Instruction), Bytes -> Dict(Bytes, Point)
at_ = |cache, data, elem| {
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

	at_(Dict.empty(), dict, shovel).get(shovel)
}

Line : (Bytes, Instruction)

all_instructions : Data -> Dict(Bytes, List(Line))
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

	var $output = Dict.empty()
	for (from, instruction) in data {
		match instruction {
			At(_, _) => {
				$output = $output |> append_to_list(from, (from, instruction))
			}
			From(_, _, to) => {
				$output = $output
					|> append_to_list(from, (from, instruction))
					|> append_to_list(to, (from, instruction))
			}
			Between(a, b) => {
				$output = $output
					|> append_to_list(from, (from, instruction))
					|> append_to_list(a, (from, instruction))
					|> append_to_list(b, (from, instruction))
			}
		}
	}
	$output.map(
		|_, lst| lst.sort_by(
			|(_, instruction)| {
				match instruction {
					At(_, _) => 0
					From(_, _, _) => 1
					Between(_, _) => 2
				}
			},
		),
	)
}

from_between = |dict, a, b| {
	match dict.get(a) {
		Ok(lst) => {
			for row in lst {
				match row {
					(from, From(x, y, to)) => {
						if to == b {
							return Ok((x, y))
						} else if from == b {
							return Ok((-x, -y))
						} else {}
					}
					_ => {}

				}
			}
		}
		_ => {}
	}
	Err(No)
}

extra_shifts : Data -> List(_)
extra_shifts = |instructions| {
	dict = all_instructions(instructions)
	var $output = []
	for (from1, i1) in instructions {
		for (from2, i2) in instructions {
			if from1 != from2 {
				if i1 == i2 {
					dbg (Str.from_utf8_lossy(from1), Str.from_utf8_lossy(from2))
				}
				match (i1, i2) {
					(Between(a1, b1), Between(a2, b2)) => {
						{
							d1 = from_between(dict, a1, a2)
							d2 = from_between(dict, b1, b2)
							if d1 == d2 {
								match d1 {
									Ok((x, y)) => {
										$output = $output.append((from1, From(x, y, from2)))
									}
									_ => {}
								}
							}
						}
						{
							d1 = from_between(dict, a1, b2)
							d2 = from_between(dict, b1, a2)
							if d1 == d2 {
								match d1 {
									Ok((x, y)) => {
										$output = $output.append((from1, From(x, y, from2)))
									}
									_ => {}
								}
							}
						}
					}
					_ => {}
				}
			}
		}
	}
	$output
}

loop = |instructions| {
	var $prev = 1
	var $cache = Dict.empty()
	while $prev != $cache.len() {
		$prev = $cache.len()
		dbg $cache.len()
		for (from, instruction) in instructions {
			match instruction {
				At(x, y) => {
					$cache = $cache.insert(from, (x, y))
				}
				From(dx, dy, other) => {
					match ($cache.get(from), $cache.get(other)) {
						(Ok((x, y)), Err(KeyNotFound)) => {
							pos = (x - dx, y - dy)
							$cache = $cache.insert(other, pos)
						}
						(Err(KeyNotFound), Ok((x, y))) => {
							pos = (x + dx, y + dy)
							$cache = $cache.insert(from, pos)
						}
						_ => {}
					}
				}
				Between(a, b) => {
					match ($cache.get(from), $cache.get(a), $cache.get(b)) {
						(Err(KeyNotFound), Ok((xa, ya)), Ok((xb, yb))) => {
							pos = ((xa + xb) / 2, (ya + yb) / 2)
							$cache = $cache.insert(from, pos)
						}
						(Ok((xfrom, yfrom)), Err(KeyNotFound), Ok((xb, yb))) => {
							dx = xfrom - xb
							dy = yfrom - yb
							pos = (xfrom + dx, yfrom + dy)
							$cache = $cache.insert(a, pos)
						}
						(Ok((xfrom, yfrom)), Ok((xa, ya)), Err(KeyNotFound)) => {
							dx = xfrom - xa
							dy = yfrom - ya
							pos = (xfrom + dx, yfrom + dy)
							$cache = $cache.insert(b, pos)
						}
						_ => {}
					}
				}
			}
		}
	}
	$cache
}

explore = |{ cache: var $cache, instructions, visited: var $visited, at, depth }| {
	match $cache.get(at) {
		Ok(elem) => { cache: $cache, got: Ok(elem), visited: $visited }
		Err(KeyNotFound) => {
			lines = instructions.get(at) ?? crash "at '${Str.from_utf8_lossy(at)}' must be in instructions"
			for (from, instruction) in lines {
				if !$visited.contains((from, instruction)) {
					$visited = $visited.insert((from, instruction))
					match instruction {
						At(x, y) => {
							dbg ("FOUND", Str.from_utf8_lossy(at), "AT")
							return { cache: $cache.insert(from, (x, y)), got: Ok((x, y)), visited: $visited }
						}
						From(dx, dy, other) => {
							if other == at {
								{ cache: $cache, visited: $visited, got } = explore({ cache: $cache, instructions, visited: $visited, at: from, depth: depth + 1 })
								match got {
									Ok((x, y)) => {
										pos = (x + dx, y + dy)
										dbg ("FOUND", Str.from_utf8_lossy(at), "FROM")
										return { cache: $cache.insert(at, pos), visited: $visited, got: Ok(pos) }
									}
									Err(Incomplete) => {}
								}
							} else {
								{ cache: $cache, visited: $visited, got } = explore({ cache: $cache, instructions, visited: $visited, at: other, depth: depth + 1 })
								match got {
									Ok((x, y)) => {
										pos = (x - dx, y - dy)
										dbg ("FOUND", Str.from_utf8_lossy(at), "FROM")
										return { cache: $cache.insert(at, pos), visited: $visited, got: Ok(pos) }
									}
									Err(Incomplete) => {}
								}
							}
						}
						Between(a, b) => {
							if from == at {
								{ cache: $cache, visited: $visited, got: at1 } = explore({ cache: $cache, instructions, visited: $visited, at: a, depth: depth + 1 })
								{ cache: $cache, visited: $visited, got: at2 } = explore({ cache: $cache, instructions, visited: $visited, at: b, depth: depth + 1 })
								match (at1, at2) {
									(Ok((x1, y1)), Ok((x2, y2))) => {
										pos = ((x1 + x2) / 2, (y1 + y2) / 2)
										dbg ("FOUND", Str.from_utf8_lossy(at), "BETWEEN")
										return { cache: $cache.insert(at, pos), visited: $visited, got: Ok(pos) }
									}
									_ => {}
								}
							} else if a == at {
								{ cache: $cache, visited: $visited, got: at1 } = explore({ cache: $cache, instructions, visited: $visited, at: from, depth: depth + 1 })
								{ cache: $cache, visited: $visited, got: at2 } = explore({ cache: $cache, instructions, visited: $visited, at: b, depth: depth + 1 })
								match (at1, at2) {
									(Ok((x1, y1)), Ok((x2, y2))) => {
										dx = x1 - x2
										dy = y1 - y2
										pos = (x1 + dx, y1 + dy)
										dbg ("FOUND", Str.from_utf8_lossy(at), "BETWEEN")
										return { cache: $cache.insert(at, pos), visited: $visited, got: Ok(pos) }
									}
									_ => {}
								}
							} else {
								{ cache: $cache, visited: $visited, got: at1 } = explore({ cache: $cache, instructions, visited: $visited, at: a, depth: depth + 1 })
								{ cache: $cache, visited: $visited, got: at2 } = explore({ cache: $cache, instructions, visited: $visited, at: from, depth: depth + 1 })
								match (at1, at2) {
									(Ok((x1, y1)), Ok((x2, y2))) => {
										dx = x2 - x1
										dy = y2 - y1
										pos = (x1 + dx, y1 + dy)
										dbg ("FOUND", Str.from_utf8_lossy(at), "BETWEEN")
										return { cache: $cache.insert(at, pos), visited: $visited, got: Ok(pos) }
									}
									_ => {}
								}
							}
						}
					}
					$visited = $visited # .remove((from, instruction))
				}
			}
			{ cache: $cache, got: Err(Incomplete), visited: $visited }
		}
	}
}

answer2 : Data -> Try((I64, I64), _)
answer2 = |data| {
	target = "X".to_utf8()
	x = loop(data.concat(extra_shifts(data)))
	# dbg extra_shifts(data).map(
	# 	|(from, From(x, y, to))| {
	# 		(Str.from_utf8_lossy(from), From(x, y, Str.from_utf8_lossy(to)))
	# 	},
	# )
	x.get(target)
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
