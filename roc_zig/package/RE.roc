RE :: [].{}

Token := [Atom(List(U8)), OneOf(Box(Token), Box(Token)), Any(Box(Token))]

Expression := List(Token)

Node := { next : Dict(U8, U64), accepts : Bool }.{
	new = || {
		Node.{ next: Dict.empty(), accepts: False }
	}
}

NodeList := {
	data : Dict(U8, Node),
}.{
	new = || {
		NodeList.({ data: Dict.empty() })
	}

	new_node = || {
		{ next: Dict.empty(), accepts: False }
	}

	insert = |{ data }, k, v| {
		NodeList.({ data: data.insert(k, v) })
	}
}

expect {
	var $nodes = NodeList.new()
	$nodes = $nodes.insert(0, Node.new())
	dbg $nodes.data
	dbg Dict.empty().insert(1, "a")
	True
}
