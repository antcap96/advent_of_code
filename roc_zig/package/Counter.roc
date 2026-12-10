Counter(a) :: Dict(a, U64).{
	empty : () -> Counter(a)
	empty = || Counter.(Dict.empty())

	from_list : List(a) -> Counter(a) where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	from_list = |lst| {
		lst.fold(Counter.empty(), Counter.add)
	}

	add : Counter(a), a -> Counter(a) where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	add = |Counter.(dict), elem| {
		Counter.(
			dict.update(
				elem,
				|possible_value| match possible_value {
					Err(Missing) => Ok(1)
					Ok(value) => Ok(value + 1)
				},
			),
		)
	}

	get : Counter(a), a -> U64 where [a.is_eq : a, a -> Bool, a.to_hash : a, Hasher -> Hasher]
	get = |Counter.(dict), elem| {
		dict.get(elem).ok_or(0)
	}

	elements_by_frequency : Counter(a) -> List(a)
	elements_by_frequency = |Counter.(dict)| {
		dict.to_list().sort_by_reversed(|(_k, v)| v).map(|(k, _v)| k)
	}

	top3 : Counter(a) -> List(a)
	top3 = |counter| {
		counter.elements_by_frequency().take_first(3)
	}

	bot3 : Counter(a) -> List(a)
	bot3 = |counter| {
		counter.elements_by_frequency().take_last(3)
	}

	to_inspect = |Counter.(dict)| {
		"Counter(${Str.inspect(dict)})"
	}
}
