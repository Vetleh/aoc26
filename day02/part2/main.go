package main

import (
	"bytes"
	"io"
	"os"

	"aoc26/day02/internal/colors"
)

func main() {
	fileData, _ := io.ReadAll(os.Stdin)
	lowest := 0
	
	for _, data := range fileData {
		if !bytes.Equal([]byte{data}, []byte("\n")) {
			colorNumber := colors.Number(data)

		if colorNumber != 0 && (lowest == 0 || colorNumber < lowest) {
    	lowest = colorNumber
}		}
	}
	if((len(fileData) - 2) * 6 + lowest != 6451){
		panic("Feil svar")
	}
}
