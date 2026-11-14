Md5 :: {}.{
	hash : Str -> Str
	hash = |str| {
		state = Chunk.from_message(str.to_utf8()).fold(initial_state, func)
		state.to_hash()
	}
}

unwrap = |try| match try {
	Ok(ok) => ok
	Err(err) => crash Str.inspect(err)
}

get_ = |lst, i| unwrap(lst.get(i))

hex : U32 -> Str
hex = |num| {
	(num.shr_wrap(4).mod_by(16) |> hex_4bits)
		.concat(num.shr_wrap(0).mod_by(16) |> hex_4bits)
		.concat(num.shr_wrap(12).mod_by(16) |> hex_4bits)
		.concat(num.shr_wrap(8).mod_by(16) |> hex_4bits)
		.concat(num.shr_wrap(20).mod_by(16) |> hex_4bits)
		.concat(num.shr_wrap(16).mod_by(16) |> hex_4bits)
		.concat(num.shr_wrap(28).mod_by(16) |> hex_4bits)
		.concat(num.shr_wrap(24).mod_by(16) |> hex_4bits)
}

rotateleft = |num, n| {
	num.shl_wrap(n).bitwise_or(num.shr_zf_wrap(32 - n))
}

hex_4bits = |bits| {
	match bits {
		10 => "a"
		11 => "b"
		12 => "c"
		13 => "d"
		14 => "e"
		15 => "f"
		_ => bits.to_str()
	}
}

Chunk := { lst : List(U8) }.{
	new_exact : List(U8) -> Chunk
	new_exact = |lst| {
		{ lst }
	}

	from_message : List(U8) -> List(Chunk)
	from_message = |lst| {
		bit_len = lst.len() * 8
		var $lst = lst.append(0x80)
		# Pad with zeros until 8 bytes are left in the last 64-byte chunk
		$lst = $lst.concat(List.repeat(0, (120 - $lst.len().mod_by(64)).mod_by(64)))
		# Message length in bits, as a little-endian U64
		for i in 0..<8 {
			$lst = $lst.append(bit_len.shr_wrap(8 * i).to_u8_wrap())
		}

		$lst.chunks_of(64).map(Chunk.new_exact)
	}

	chunks : Chunk -> List(U32)
	chunks = |{ lst: chunk }| {
		chunk.chunks_of(4).map(
			|quartet| match quartet {
				[a, b, c, d] => d.to_u32().shl_wrap(24) + c.to_u32().shl_wrap(16) + b.to_u32().shl_wrap(8) + a.to_u32()
				_ => crash "hope not: ${Str.inspect(quartet)}"
			},
		)
	}
}

State := { a : U32, b : U32, c : U32, d : U32 }.{
	to_hash : State -> Str
	to_hash = |{ a, b, c, d }| {
		hex(a).concat(hex(b)).concat(hex(c)).concat(hex(d))
	}

	update: State, State -> State
	update = |{a: a0, b: b0, c: c0, d: d0}, {a,b,c,d}| {
    	{
    		a: a0.plus_wrap(a),
    		b: b0.plus_wrap(b),
    		c: c0.plus_wrap(c),
    		d: d0.plus_wrap(d),
    	}
	}
}

s : List(U8)
s = [7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21]

k = [0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, 0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501, 0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be, 0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821, 0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa, 0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8, 0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed, 0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a, 0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c, 0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70, 0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05, 0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665, 0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039, 0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1, 0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1, 0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391]

initial_state : State
initial_state = { a: 0x67452301, b: 0xefcdab89, c: 0x98badcfe, d: 0x10325476 }

func : State, Chunk -> State
func = |state0, chunk| {
	m = chunk.chunks()

	var $state = state0
	for i in 0..<64 {
		{ a, b, c, d } = $state
		(f, g) = if 0 <= i and i <= 15 {
			(
				(b.bitwise_and(c)).bitwise_or((b.bitwise_not()).bitwise_and(d)),
				i,
			)
		} else if 16 <= i and i <= 31 {
			(
				d.bitwise_and(b).bitwise_or(d.bitwise_not().bitwise_and(c)),
				(5 * i + 1).mod_by(16),
			)
		} else if 32 <= i and i <= 47 {
			(
				b.bitwise_xor(c).bitwise_xor(d),
				(3 * i + 5).mod_by(16),
			)
		} else {
			(
				c.bitwise_xor(b.bitwise_or(d.bitwise_not())),
				(7 * i).mod_by(16),
			)
		}

		f2 = f.plus_wrap(a).plus_wrap(get_(k, i)).plus_wrap(get_(m, g))
		new_a = d
		new_d = c
		new_c = b
		new_b = b.plus_wrap(rotateleft(f2, get_(s, i)))

		$state = {
			a: new_a,
			b: new_b,
			c: new_c,
			d: new_d,
		}
	}
	state0.update($state)
}

expect {
	Md5.hash("asd") == "7815696ecbf1c96e6894b779456d330e"
}

expect {
	Md5.hash("") == "d41d8cd98f00b204e9800998ecf8427e"
}

# 43 bytes: bit length (344) no longer fits in one byte
expect {
	Md5.hash("The quick brown fox jumps over the lazy dog") == "9e107d9d372bb6826bd81d3542a419d6"
}

# 55 bytes: longest input that still fits in a single chunk
expect {
	Md5.hash("a".repeat(55)) == "ef1772b6dff9a122358552954ad0df65"
}

# 56 bytes: shortest input that needs two chunks
expect {
	Md5.hash("a".repeat(56)) == "3b0c8ac703f828b04c6c197006d17218"
}

# 80 bytes: RFC 1321 test vector
expect {
	Md5.hash("12345678901234567890123456789012345678901234567890123456789012345678901234567890") == "57edf4a22be3c955ac49da2e2107b67a"
}
