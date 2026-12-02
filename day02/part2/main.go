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
	length := 0
	lowest := 0
	breakLine := "\n"
	for _, data := range fileData {
		if !bytes.Equal([]byte{data}, []byte(breakLine)) {
			length++

			colorNumber := colors.Number(data)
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
