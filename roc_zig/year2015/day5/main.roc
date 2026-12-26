app [main!] {
	aoc: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.Path
import pf.Stdout
import aoc.Aoc

vowels_rule = |str| {
	str.to_utf8().count_if(
		|c| match c {
			'a' | 'e' | 'i' | 'o' | 'u' => True
			_ => False
		},
	) >= 3
}

double_letter_rule = |str| {
	aux = |bytes| {
		match bytes {
			[first, second, ..] if first == second => True
			[_, .. as rest] => aux(rest)
			[] => False

		}
	}
	aux(str.to_utf8())
}

doesnt_contain_bad_pairs = |str| {
	!str.contains("ab") and
		!str.contains("cd") and
			!str.contains("pq") and
				!str.contains("xy")
}

rules : List(Str -> Bool)
rules = [vowels_rule, double_letter_rule, doesnt_contain_bad_pairs]

parse : Str -> List(Str)
parse = |data| {
	data.trim_end().split_on("\n")
}

answer1 : List(Str) -> U64
answer1 = |data| {
	data.count_if(|row| rules.all(|f| f(row)))
}

answer2 : List(Str) -> Try(U64, [BasementNotReached])
answer2 = |_data| {
	Ok(1)
}

main! = |_args| {
	input_path = Aoc.input_path!({ year: 2015, day: 5 })?
	input = input_path.read_utf8!()?
	data = parse(input)
	ans1 = answer1(data)
	Stdout.line!("Answer1: ${ans1.to_str()}")?
	ans2 = answer2(data)
	Stdout.line!("Answer2: ${Str.inspect(ans2)}")?
	Ok({})
}

# Tests

expect double_letter_rule("ugknbfddgicrmopn")
expect doesnt_contain_bad_pairs("ugknbfddgicrmopn")
expect vowels_rule("ugknbfddgicrmopn")
expect double_letter_rule("aaa")
expect doesnt_contain_bad_pairs("aaa")
expect vowels_rule("aaa")
expect !double_letter_rule("jchzalrnumimnmhp")
expect !doesnt_contain_bad_pairs("haegwjzuvuyypxyu")
expect !vowels_rule("dvszwmarrgswjxmb")
