package main

import (
	"bytes"
	"fmt"
	"io"
	"os"
)

type Color int

func main() {
	fileData, _ := io.ReadAll(os.Stdin)
	const (
		r Color = 0
		o Color = 1
		y Color = 2
		g Color = 3
		b Color = 4
		v Color = 5
	)

	var colorByCode = map[string]Color{
		"r": r,
		"o": o,
		"y": y,
		"g": g,
		"b": b,
		"v": v,
	}
	length := 0
	lowest := 0
	breakLine := "\n"
	for _, data := range fileData {
		if !bytes.Equal([]byte{data}, []byte(breakLine)) {
			length++

			color, _ := colorByCode[string(data)]
			colorNumber := int(color)
			if colorNumber != 0 && lowest == 0 {
				lowest = colorNumber
			} else if colorNumber != 0 && colorNumber < lowest {
				lowest = colorNumber
			}
		} else {
			fmt.Printf("Distance: %d\n", (length-1)*6+lowest)
		}
	}
}
