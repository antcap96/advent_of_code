app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

Present :: { l : U64, w : U64, h : U64 }.{
	from_str : Str -> Try(Present, _)
	from_str = |line| {
		match line.split_on("x") {
			[l, w, h] => Ok({
				l: U64.from_str(l).map_err(|_| BadNumber(l))?,
				w: U64.from_str(w).map_err(|_| BadNumber(w))?,
				h: U64.from_str(h).map_err(|_| BadNumber(h))?,
			})
			parts => Err(IncorrectNumberOfElements(parts.len()))
		}
	}

	area : Present -> U64
	area = |{ l, w, h }| {
		2 * (l * w + w * h + h * l)
	}

	smallest_side_area : Present -> U64
	smallest_side_area = |{ l, w, h }| {
		(l * w).min(l * h).min(w * h)
	}

	volume : Present -> U64
	volume = |{ l, w, h }| {
		l * w * h
	}

	smallest_perimeter : Present -> U64
	smallest_perimeter = |{ l, w, h }| {
		2 * (l + w).min(l + h).min(w + h)
	}
}

parse : Str -> Try(List(Present), _)
parse = |data| {
	data.trim_end().split_on("\n").map_try(Present.from_str)
}

answer1 : List(Present) -> U64
answer1 = |data| {
	data.map(|present| present.area() + present.smallest_side_area()).sum()
}

answer2 : List(Present) -> U64
answer2 = |data| {
	data.map(|present| present.volume() + present.smallest_perimeter()).sum()
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2015, day: 2 })?
	input = input_path.read_utf8!()?
	data = parse(input)?
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${ans1.to_str()}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${ans2.to_str()}")?
	Ok({})
}

# Tests

expect answer1(parse("2x3x4")?) == 58
expect answer1(parse("1x1x10")?) == 43

expect answer2(parse("2x3x4")?) == 34
expect answer2(parse("1x1x10")?) == 14
