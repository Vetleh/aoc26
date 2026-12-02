package main

import (
	"bytes"
	"fmt"
	"io"
	"os"

	"aoc26/day02/internal/colors"
)

func main() {
	fileData, _ := io.ReadAll(os.Stdin)
	breakLine := "\n"
	curr := 0
	laps := 0
	for _, data := range fileData {
		if !bytes.Equal([]byte{data}, []byte(breakLine)) {
			colorNumber := colors.Number(data)
			if curr >= colorNumber {
				laps++
			}
			curr = colorNumber

		} else {
			fmt.Printf("Distance: %d\n", laps*6+curr)
			curr = 0
			laps = 0
		}
	}
}
