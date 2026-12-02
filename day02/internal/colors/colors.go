package colors

type color int

const (
	r color = 0
	o color = 1
	y color = 2
	g color = 3
	b color = 4
	v color = 5
)

var colorCode = map[byte]color{
	'r': r,
	'o': o,
	'y': y,
	'g': g,
	'b': b,
	'v': v,
}

func Number(code byte) int {
	return int(colorCode[code])
}
