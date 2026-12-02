// BENCHMARK: skip
package main

import (
	"fmt"
	"bytes"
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
	breakLine := "\n"
	curr := 0
	laps := 0
	for _, data := range fileData {
  	if !bytes.Equal([]byte{data}, []byte(breakLine)) {
			color, _ := colorByCode[string(data)]
			colorNumber := int(color)
			if(curr >= colorNumber){
				fmt.Printf("cn: %d\n", colorNumber)	
				fmt.Printf("curr: %d\n", curr)
				laps++;
			}
			curr = colorNumber

  	} else {
    		fmt.Printf("Laps: %d\n", laps)	
				fmt.Printf("Curr: %d\n", curr)
				fmt.Printf("Distance: %d\n", laps * 6 + curr)
				curr = 0
				laps = 0
		}
	}
}
