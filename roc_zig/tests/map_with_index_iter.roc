app [main!] {
	pf: platform "https://github.com/lukewilliamboswell/roc-platform-template-zig/releases/download/1.0.0/AnZoxzoGPtSGQ15EQh6pBeeaHJ7aizP9MQhK81dES3Uq.tar.zst",
}

import pf.Stdin
import pf.Stdout

# iter with_index, mirroring ../package/Aoc.roc
with_index = |iter| {
	Iter.custom(
		{ idx: 0, current: iter },
		iter.size_hint(),
		|{ idx, current }| {
			next = |iter2| {
				match iter2.next() {
					Done => Done
					Skip({ rest }) => next(rest)
					One({ item, rest }) => One({ item, rest })
				}
			}
			match next(current) {
				Done => Err(NoMore)
				One({ item, rest }) => Ok(((item, idx), { idx: idx + 1, current: rest }))
			}
		},
	)
}

parse_numbers : List(Str) -> Try(List(U64), _)
parse_numbers = |lines| {
	lines.map_try(|line| U64.from_str(line).map_err(|_| BadNum(line)))
}

main! = |_args| {
	var $lines = []
	var $continue = True
	while $continue {
		line = Stdin.line!({})?
		if line == "" {
			$continue = False
		} else {
			$lines = List.append($lines, line)
		}
	}

	numbers = parse_numbers($lines)?

	# with_index attaches each element's index (map_with_index analog);
	# multiply by index and accumulate the sum in the for loop
	var $sum = 0
	for (n, index) in numbers.iter() |> with_index {
		$sum = $sum + n * index
	}

	Stdout.line!("Sum: ${Str.inspect($sum)}")?
	Ok({})
}
