app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc
import Md5

parse : Str -> Str
parse = |str| str.trim_end()

answer1 : Str -> Try(U64, [NotFound])
answer1 = |data| {
	for i in 0..<2000000 {
		if Md5.hash(data.concat(i.to_str())).starts_with("00000") {
			return Ok(i)
		}
	}
	Err(NotFound)
}

answer2 : Str -> Try(U64, [NotFound])
answer2 = |data| {
	for i in 0..<20000000 {
		if Md5.hash(data.concat(i.to_str())).starts_with("000000") {
			return Ok(i)
		}
	}
	Err(NotFound)
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2015, day: 4 })?
	input = input_path.read_utf8!()?
	data = parse(input)
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${Str.inspect(ans1)}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests

ans1 = |str| parse(str) |> answer1

expect ans1("abcdef") == Ok(609043)
expect ans1("pqrstuv") == Ok(1048970)
