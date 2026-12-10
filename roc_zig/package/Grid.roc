import Aoc

Grid(a) :: { data : List(a), h : U64, w : U64 }.{
	from_iter : Iter(List(a)) -> Try(Grid(a), [InconsistentWidth({ so_far : U64, got : U64 }), EmptyIter, EmptyRow])
	from_iter = |iter| {
		var $data = []
		{ item, rest } = Aoc.advance(iter)?
		w = item.len()
		if w == 0 {
			return Err(EmptyRow)
		}
		$data = $data.concat(item)
		for row in rest {
			if row.len() != w {
				return Err(InconsistentWidth({ so_far: w, got: row.len() }))
			}
			$data = $data.concat(row)
		}
		Ok({ data: $data, w, h: $data.len() / w })
	}

	from_iter_try : Iter(Try(List(a), [..others])) -> Try(Grid(a), [InconsistentWidth({ so_far : U64, got : U64 }), EmptyIter, EmptyRow, ..others])
	from_iter_try = |iter| {
		var $data = []
		{ item: try_item, rest } = Aoc.advance(iter)?
		item = try_item?
		w = item.len()
		if w == 0 {
			return Err(EmptyRow)
		}
		$data = $data.concat(item)
		for try_row in rest {
			row = try_row?
			if row.len() != w {
				return Err(InconsistentWidth({ so_far: w, got: row.len() }))
			}
			$data = $data.concat(row)
		}
		Ok({ data: $data, w, h: $data.len() / w })
	}

	get : Grid(a), (U64, U64) -> Try(a, [OutOfBounds])
	get = |{ data, h, w }, (i, j)| {
		if i >= h or j >= w {
			return Err(OutOfBounds)
		}
		data.get(i * w + j)
	}

	width : Grid -> U64
	width = |grid| grid.w

	height : Grid -> U64
	height = |grid| grid.h
}
