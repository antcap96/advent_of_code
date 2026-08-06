app [main!] {
	pf: platform "https://github.com/lukewilliamboswell/roc-platform-template-zig/releases/download/1.0.0/AnZoxzoGPtSGQ15EQh6pBeeaHJ7aizP9MQhK81dES3Uq.tar.zst",
}

import pf.Stdout
import "../../../inputs/2020/day4.txt" as input : Str

MaybeField : [With(Str), Missing]

maybe_field_from_result = |res| {
	match res {
		Ok(ok) => With(ok)
		Err(_) => Missing
	}
}

Passport := {
	byr : MaybeField,
	iyr : MaybeField,
	eyr : MaybeField,
	hgt : MaybeField,
	hcl : MaybeField,
	ecl : MaybeField,
	pid : MaybeField,
	cid : MaybeField,
}.{
	from_dict : Dict(Str, Str) -> Passport
	from_dict = |dict| {
		{
			byr: dict.get("byr") |> maybe_field_from_result,
			iyr: dict.get("iyr") |> maybe_field_from_result,
			eyr: dict.get("eyr") |> maybe_field_from_result,
			hgt: dict.get("hgt") |> maybe_field_from_result,
			hcl: dict.get("hcl") |> maybe_field_from_result,
			ecl: dict.get("ecl") |> maybe_field_from_result,
			pid: dict.get("pid") |> maybe_field_from_result,
			cid: dict.get("cid") |> maybe_field_from_result,
		}
	}
	parse : Str -> Try(Passport, _)
	parse = |str| {
		str.replace_each("\n", " ")
			.split_on(" ")
			.map_try(
				|field| match field.split_first(":") {
					Ok({ before, after }) => Ok((before, after))
					Err(NotFound) => Err(MissingColonIn(field))
				},
			)?
			|> Dict.from_list
			|> Passport.from_dict
			|> Ok
	}

}

parse_input : Str -> Try(List(Passport), _)
parse_input = |str| {
	str.trim_end().split_on("\n\n").map_try(Passport.parse)
}

calc_answer1 : List(Passport) -> U64
calc_answer1 = |list| {
	list.count_if(
		|passport|
			match passport {
				{
					byr: With(_),
					iyr: With(_),
					eyr: With(_),
					hgt: With(_),
					hcl: With(_),
					ecl: With(_),
					pid: With(_),
					cid: _,
				} => True
				_ => False
			},
	)
}

num_between = |str, low, high| {
	match U16.from_str(str) {
		Ok(num) => num >= low and num <= high
		_ => False
	}
}

height_check = |str| {
	if str.ends_with("cm") {
		num_between(str.drop_suffix("cm"), 150, 193)
	} else if str.ends_with("in") {
		num_between(str.drop_suffix("in"), 59, 76)
	} else {
		False
	}
}

hex_color_check = |str| {
	str.starts_with("#") and
		(str.to_utf8().len() == 7) and
			str.drop_prefix("#").to_utf8().all(|elem| (elem >= '0' and elem <= '9') or (elem >= 'a' and elem <= 'f'))
}

eye_color_check = |str|
	match str {
		"amb" | "blu" | "brn" | "gry" | "grn" | "hzl" | "oth" => True
		_ => False
	}

id_check = |str| {
	str.to_utf8().len() == 9 and
		str.to_utf8().all(|elem| (elem >= '0' and elem <= '9'))
}

is_valid2_elements : Passport -> List(Bool)
is_valid2_elements = |passport|
	match passport {
		{
			byr: With(byr),
			iyr: With(iyr),
			eyr: With(eyr),
			hgt: With(hgt),
			hcl: With(hcl),
			ecl: With(ecl),
			pid: With(pid),
			cid: _,
		} =>
			[
				num_between(byr, 1920, 2002),
				num_between(iyr, 2010, 2020),
				num_between(eyr, 2020, 2030),
				height_check(hgt),
				hex_color_check(hcl),
				eye_color_check(ecl),
				id_check(pid),
			]
		_ => [False]
	}

is_valid2 : Passport -> Bool
is_valid2 = |passport|
	is_valid2_elements(passport).all(|x| x)

calc_answer2 : List(Passport) -> U64
calc_answer2 = |list|
	list.count_if(is_valid2)

main! = |_args| {
	parsed = parse_input(input)?

	answer1 = calc_answer1(parsed)
	Stdout.line!("Answer1: ${Str.inspect(answer1)}")?

	answer2 = calc_answer2(parsed)
	Stdout.line!("Answer2: ${Str.inspect(answer2)}")?
	Ok({})
}

test_input =
	\\ecl:gry pid:860033327 eyr:2020 hcl:#fffffd
	\\byr:1937 iyr:2017 cid:147 hgt:183cm
	\\
	\\iyr:2013 ecl:amb cid:350 eyr:2023 pid:028048884
	\\hcl:#cfa07d byr:1929
	\\
	\\hcl:#ae17e1 iyr:2013
	\\eyr:2024
	\\ecl:brn pid:760753108 byr:1931
	\\hgt:179cm
	\\
	\\hcl:#cfa07d eyr:2025 pid:166559648
	\\iyr:2011 ecl:brn hgt:59in

expect {
	value =
		test_input
			|> parse_input
			.map_ok(calc_answer1)
	value == Ok(2)
}
expect {
	value =
		\\eyr:1972 cid:100
		\\hcl:#18171d ecl:amb hgt:170 pid:186cm iyr:2018 byr:1926
		\\
		\\iyr:2019
		\\hcl:#602927 eyr:1967 hgt:170cm
		\\ecl:grn pid:012533040 byr:1946
		\\
		\\hcl:dab227 iyr:2012
		\\ecl:brn hgt:182cm pid:021572410 eyr:2020 byr:1992 cid:277
		\\
		\\hgt:59cm ecl:zzz
		\\eyr:2038 hcl:74454a iyr:2023
		\\pid:3556412378 byr:2007
			|> parse_input
			.map_ok(|lst| lst.map(is_valid2))
	value == Ok(List.repeat(False, 4))
}
expect {
	value =
		\\pid:087499704 hgt:74in ecl:grn iyr:2012 eyr:2030 byr:1980
		\\hcl:#623a2f
		\\
		\\eyr:2029 ecl:blu cid:129 byr:1989
		\\iyr:2014 pid:896056539 hcl:#a97842 hgt:165cm
		\\
		\\hcl:#888785
		\\hgt:164cm byr:2001 iyr:2015 cid:88
		\\pid:545766238 ecl:hzl
		\\eyr:2022
		\\
		\\iyr:2010 hgt:158cm hcl:#b6652a ecl:blu byr:1944 eyr:2021 pid:093154719
			|> parse_input
			.map_ok(|lst| lst.map(is_valid2_elements))
	value == Ok(List.repeat(List.repeat(True, 7), 4))
}
