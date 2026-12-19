app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

Data : { data : List((U64, List(U64))), max : U64 }

parse_row : Str -> Try((U64, List(U64)), _)
parse_row = |row| {
	match row.split_on("-") {
		[left, right] => {
			Ok((
				U64.from_str(left).map_err(|_| InvalidNum(left))?,
				right.split_on(",").map_try(
					|num| U64.from_str(num).map_err(|_| InvalidNum(num)),
				)?,
			))
		}
		_ => Err(MissingDash(row))
	}
}

parse : Str -> Try(Data, _)
parse = |input| {
	data = input.trim_end().split_on("\n").map_try(parse_row)?
	max = data.fold(
		0,
		|curr, (left, right)| {
			curr.max(left).max(right.max().ok_or(0))
		},
	)
	Ok({ data, max })
}

AdjacencyList : List(Set(U64))

adjacency_list : Data -> AdjacencyList
adjacency_list = |{ data, max }| {
	var $output = List.repeat(Set.empty(), max + 1)
	for (left, right) in data {
		for elem in right {
			$output = $output.update(left, |row| row.insert(elem)) ?? crash "impossible"
			$output = $output.update(elem, |row| row.insert(left)) ?? crash "impossible"
		}
	}
	$output
}

extremes : AdjacencyList, U64 -> (List(U64), U64)
extremes = |al, from| {
	var $visited = Set.empty()
	var $to_visit = []
	var $next_to_visit = Set.single(from)
	var $distance = 0
	while !$next_to_visit.is_empty() {
		$to_visit = $next_to_visit.to_list()
		$next_to_visit = Set.empty()
		for elem in $to_visit {
			if !$visited.contains(elem) {
				$visited = $visited.insert(elem)
				$next_to_visit = $next_to_visit.union(al.get(elem) ?? crash "impossible")
			}
		}
		$next_to_visit = $next_to_visit.difference($visited)
		$distance = $distance + 1
	}
	($to_visit, $distance)
}

at_distance = |al, from, distance| {
	var $visited = Set.empty()
	var $to_visit = []
	var $next_to_visit = Set.single(from)
	for _ in 0..=distance {
		# TODO: does 1 extra iter of uncessary work
		$to_visit = $next_to_visit.to_list()
		$next_to_visit = Set.empty()
		for elem in $to_visit {
			if !$visited.contains(elem) {
				$visited = $visited.insert(elem)
				$next_to_visit = $next_to_visit.union(al.get(elem) ?? crash "impossible")
			}
		}
		$next_to_visit = $next_to_visit.difference($visited)
	}
	$to_visit
}

answer1 : Data -> U64
answer1 = |data| {
	al = adjacency_list(data)

	(edges1, _) = extremes(al, 1)
	edge1 = edges1.first() ?? crash "impossible"
	(edges2, width) = extremes(al, edge1)
	edge2 = edges2.first() ?? crash "impossible"

	candidates = at_distance(al, edge1, width / 2)
	for candidate in candidates {
		(edges, _) = extremes(al, candidate)
		if [edge1, edge2].all(|edge| edges.contains(edge)) {
			return candidate
		}
	}
	0
}

answer2 : Data -> U64
answer2 = |data| {
    # idea: place everything into a grid, starting from the center
    # when finished, shift -> rotate -> flip based on the 3 given points
    # you don't actually need to do the operations on the points
	...
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2026, day: 6 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests
Ok(test_input) = parse(
	\\7-8
	\\6-9,8
	\\1-4,6
	\\5-7,6,2
	\\9-2,4
	\\3-1
	\\8-3
)

expect test_input.max == 9
expect test_input.data.get(1) == Ok((6, [9, 8]))
expect adjacency_list(test_input).get(6) == Ok(Set.from_list([1, 5, 8, 9]))
expect at_distance(adjacency_list(test_input), 4, 1) |> Set.from_list == [9, 1] |> Set.from_list
expect at_distance(adjacency_list(test_input), 4, 2) |> Set.from_list == [3, 6, 2] |> Set.from_list
expect {
	dbg answer1(test_input)
	answer1(test_input) == 6
}
