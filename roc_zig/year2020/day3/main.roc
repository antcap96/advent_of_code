app [main!] {
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.26.0/GddgvsGjiNXrHFW6au5i5dUDbTs8FinQdrgE2Gqmw53t.tar.zst",
	aoc: "../../package/main.roc",
}

import pf.Stdout
import aoc.Aoc
import "../../../inputs/2020/day3.txt" as input : Str

Row : List([Tree, Open])

Map : List(Row)

parse_row : Str -> Try(Row, _)
parse_row = |row| {
	row.to_utf8().map_try(
		|elem| {
			match elem {
				'.' => Ok(Open)
				'#' => Ok(Tree)
				_ => Err(InvalidChar(Str.from_utf8_lossy([elem])))
			}
		},
	)
}

parse_input : Str -> Try(Map, _)
parse_input = |str| {
	str.trim_end().split_on("\n").map_try(parse_row)
}

row_get : Row, U64 -> [Tree, Open]
row_get = |row, index| {
	match row.get_wrap(index) {
		Ok(result) => result
		Err(ListWasEmpty) => {
			crash "Impossible"
		}
	}
}

count_trees : Map, U64, U64 -> U64
count_trees = |map, right, down| {
	var $count = 0

	for (row, index) in map.iter().step_by(down) |> Aoc.with_index {
		if row_get(row, index * right) == Tree {
			$count = $count + 1
		}
	}
	$count
}

calc_answer1 : Map -> U64
calc_answer1 = |map| count_trees(map, 3, 1)

calc_answer2 : Map -> U64
calc_answer2 = |map| {
	slopes = [
		(1, 1),
		(3, 1),
		(5, 1),
		(7, 1),
		(1, 2),
	]

	slopes
		.map(|(right, down)| count_trees(map, right, down))
		.fold(1, |state, x| state * x)

}

main! = |_args| {
	parsed = parse_input(input)?

	answer1 = calc_answer1(parsed)
	Stdout.line!("Answer1: ${Str.inspect(answer1)}")?

	answer2 = calc_answer2(parsed)
	Stdout.line!("Answer2: ${Str.inspect(answer2)}")?
	Ok({})
}

test_input =
	\\..##.......
	\\#...#...#..
	\\.#....#..#.
	\\..#.#...#.#
	\\.#...##..#.
	\\..#.##.....
	\\.#.#.#....#
	\\.#........#
	\\#.##...#...
	\\#...##....#
	\\.#..#...#.#

expect {
	value =
		test_input
			|> parse_input
			|> Try.map_ok(calc_answer1)
	value == Ok(7)
}
expect {
	value =
		test_input
			|> parse_input
			|> Try.map_ok(calc_answer2)
	value == Ok(336)
}
