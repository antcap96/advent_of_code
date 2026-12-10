app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc
import aoc.Grid

Cell := [Tree, Ground].{
	from_byte : U8 -> Try(Cell, [InvalidByte(U8)])
	from_byte = |b| match b {
		'#' => Ok(Tree)
		'.' => Ok(Ground)
		_ => Err(InvalidByte(b))
	}

	is_tree : Cell -> Bool
	is_tree = |c| match c {
		Tree => True
		Ground => False
	}
}

Data : Grid(Cell)

parse : Str -> Try(Data, _)
parse = |input| {
	input.trim_end()
		.split_on("\n")
		.iter()
		.map(|line| line.to_utf8().map_try(Cell.from_byte))
		|> Grid.from_iter_try
}

answer1 : Data -> U64
answer1 = |data| {
	height = data.height()
	width = data.width()
	aux = || {
		var $total = 0
		for i in 0..<height {
			for j in 0..<width {
				if data.get((i, j))?.is_tree() {
					for k in 1..<(height - i).min(width - j) {
						if data.get((i + k, j))?.is_tree()
							and data.get((i, j + k))?.is_tree()
							and data.get((i + k, j + k))?.is_tree() {
							$total = $total + 1
						}
					}
				}
			}
		}
		Ok($total)
	}
	aux() ?? crash "invalid access"
}

answer2 : Data -> U64
answer2 = |data| {
	height = data.height()
	width = data.width()
	aux = || {
		var $total = 0
		for i in 0..<height {
			for j in 0..<width {
				if data.get((i, j))?.is_tree() {
					for k in 1..<(width - j).min(height - i) {
						for l in 0..<(width - j - k).min(i + 1) {
							if data.get((i + k, j + l))?.is_tree()
								and data.get((i + k - l, j + l + k))?.is_tree()
								and data.get((i - l, j + k))?.is_tree() {
								$total = $total + 1
							}
						}
					}
				}
			}
		}
		Ok($total)
	}
	aux() ?? crash "invalid access"
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 3 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests

Ok(test_1_1_1) = parse(
	\\#...#
	\\.....
	\\.....
	\\.....
	\\#...#
)

Ok(test_1_1_2) = parse(
	\\.#..#
	\\.....
	\\.....
	\\.#..#
	\\.....
)

Ok(test_1_1_3) = parse(
	\\.....
	\\.....
	\\.##..
	\\.##..
	\\.....
)

Ok(test_1_1_4) = parse(
	\\#.###
	\\.##.#
	\\##.##
	\\.#.#.
	\\.##.#
)

Ok(test_1_2_1) = parse(
	\\#..#
	\\.##.
	\\.##.
	\\#..#
)

Ok(test_1_2_2) = parse(
	\\#...#
	\\.....
	\\..#.#
	\\.....
	\\#.#.#
)

Ok(test_1_2_3) = parse(
	\\#...#..
	\\.......
	\\..#...#
	\\.......
	\\#...#..
	\\.......
	\\..#...#
)

Ok(test_1_2_4) = parse(
	\\.##..
	\\.##.#
	\\.....
	\\#.##.
	\\..##.
)

Ok(test_1_5) = parse(
	\\#.#.#
	\\.....
	\\#.#.#
	\\.....
	\\#.#.#
)

Ok(test_1_30) = parse(
	\\#####
	\\#####
	\\#####
	\\#####
	\\#####
)

expect answer1(test_1_1_1) == 1
expect answer1(test_1_1_2) == 1
expect answer1(test_1_1_3) == 1
expect answer1(test_1_1_4) == 1
expect answer1(test_1_2_1) == 2
expect answer1(test_1_2_2) == 2
expect answer1(test_1_2_3) == 2
expect answer1(test_1_2_4) == 2
expect answer1(test_1_5) == 5
expect answer1(test_1_30) == 30

Ok(test_2_1_1) = parse(
	\\#...#
	\\.....
	\\.....
	\\.....
	\\#...#
)

Ok(test_2_1_2) = parse(
	\\.#...
	\\....#
	\\.....
	\\#....
	\\...#.
)

Ok(test_2_1_3) = parse(
	\\..#..
	\\.....
	\\#...#
	\\.....
	\\..#..
)

Ok(test_2_1_4) = parse(
	\\....#..
	\\.......
	\\#......
	\\.......
	\\......#
	\\.......
	\\..#....
)

Ok(test_2_6_1) = parse(
	\\#..#..#
	\\.......
	\\.......
	\\#..#..#
	\\.......
	\\.......
	\\#..#..#
)

Ok(test_2_6_2) = parse(
	\\..#....
	\\....#..
	\\.#....#
	\\...#...
	\\#....#.
	\\..#....
	\\....#..
)

Ok(test_2_5) = parse(
	\\#.###
	\\.##.#
	\\##.##
	\\.#.#.
	\\.##.#
)

Ok(test_2_196) = parse(
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
)

expect answer2(test_2_1_1) == 1
expect answer2(test_2_1_2) == 1
expect answer2(test_2_1_3) == 1
expect answer2(test_2_1_4) == 1
expect answer2(test_2_6_1) == 6
expect answer2(test_2_6_2) == 6
expect answer2(test_2_5) == 5
expect answer2(test_2_196) == 196
