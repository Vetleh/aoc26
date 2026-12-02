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
	reds := 0
	oranges := 0
	yellows := 0
	greens := 0
	blues := 0
	violets := 0
	breakLine := "\n"
	for _, data := range fileData {
  	if !bytes.Equal([]byte{data}, []byte(breakLine)) {
			color, _ := colorByCode[string(data)]
			colorNumber := int(color)
			
			switch colorNumber{
			case 0:
				reds++
   		case 1:
				oranges++
   		case 2:
				yellows++
    	case 3:
				greens++
			case 4:
				blues++
			case 5:
				violets++
    }
  	} else {
			end := 0
			if(violets > 0){
				end = 5
			}
			if(blues > 0){ end = 4}
			if(greens > 0) {end = 3}
			if(yellows > 0) {end = 2}
			if(oranges > 0) {end = 1}
			fmt.Printf("Distance: %d %d\n", (reds + blues + greens + yellows + oranges + violets)*6 - 6 + end, end)
			reds = 0;
			oranges = 0
			yellows = 0
			greens = 0
			blues = 0
			violets = 0
		}
	}
}
