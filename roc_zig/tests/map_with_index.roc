app [main!] {
	pf: platform "https://github.com/lukewilliamboswell/roc-platform-template-zig/releases/download/1.0.0/AnZoxzoGPtSGQ15EQh6pBeeaHJ7aizP9MQhK81dES3Uq.tar.zst",
}

import pf.Stdin
import pf.Stdout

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

	# map_with_index: multiply each number by its index
	products = numbers.map_with_index(|n, index| n * index)

	# manual sum with a for loop (deliberately not List.sum)
	var $sum = 0
	for n in products {
		$sum = $sum + n
	}

	Stdout.line!("Sum: ${Str.inspect($sum)}")?
	Ok({})
}
