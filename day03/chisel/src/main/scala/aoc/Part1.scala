package aoc

import chisel3._
import chisel3.simulator.PeekPokeAPI.TestableData

object Part1 {
  val implemented = true // Set to true once the RTL is ready.
}

class Part1 extends PuzzleModule {
  val width: Int = 8
  val x = RegInit(0.U(16.W)) 
  val y = RegInit(0.U(16.W))
  val lastByte = RegInit(0.U(16.W))
  val done = RegInit(false.B)
  val address = RegInit(0.U(16.W))
  val isRead = RegInit(false.B)
  val currCorner = RegInit(false.B)
  val currCornerAddress = RegInit(0.U(16.W))
  val cornerToCompare = RegInit(1.U(16.W))

  val cornerFound = RegInit(false.B)

  val rectCount = RegInit(0.U(16.W))

  val xCornerLook = RegInit(1.U(16.W))
  val xCornerFound = RegInit(false.B)
  val yCornerFound = RegInit(false.B)
 
  io.in.ready := !done
  io.answer.valid := done
  io.answer.bits := lastByte
  
  val mem = SyncReadMem(2048, Vec(2, UInt(width.W)))

  when(io.in.fire) {
    when(io.in.bits.end) {
      isRead := true.B
    }.otherwise {
      when(io.in.bits.data === 35.U){
        mem.write(address, VecInit(x,y))
        address := address + 1.U
      }
      x := x + 1.U
      when(io.in.bits.data === 10.U){
        x := 0.U
        y := y + 1.U
      }
    }
  }
  
  val matched = Reg(Vec(2, UInt(width.W)))

  val diagEnable = isRead && !done && !cornerFound && (cornerToCompare < address)
  val pair = mem.read(currCornerAddress, isRead)
  val compPair = mem.read(cornerToCompare, diagEnable)
  val readValid = RegNext(diagEnable, false.B)

  when(readValid && !cornerFound && ((pair(0) - compPair(0)) === (pair(1) - compPair(1)))) {
    matched := compPair
    cornerFound := true.B
    xCornerLook := 0.U
    xCornerFound := false.B
    yCornerFound := false.B
  }.elsewhen(diagEnable) {
    cornerToCompare := cornerToCompare + 1.U
  }

  val sideEnable = cornerFound && !done && (xCornerLook < address)
  val sidePair = mem.read(xCornerLook, sideEnable)
  val sideValid = RegNext(sideEnable, false.B)

  when(sideValid && !done) {
    when((pair(1) === sidePair(1)) && (matched(0) === sidePair(0))) {
      yCornerFound := true.B
    }
    when((pair(0) === sidePair(0)) && (matched(1) === sidePair(1))) {
      xCornerFound := true.B
    }
    when(xCornerLook < address){
      xCornerLook := xCornerLook + 1.U
    }
  }

  when(cornerFound && !sideValid && (xCornerLook === address)) {
    cornerFound := false.B
  }

  when(isRead && !done && !cornerFound && !readValid && (cornerToCompare >= address)) {
    val nextCorner = currCornerAddress + 1.U
    when(nextCorner >= address) {
      done := true.B
    }.otherwise {
      currCornerAddress := nextCorner
      cornerToCompare := nextCorner + 1.U
    }
  }

  when(cornerFound && xCornerFound && yCornerFound && !done) {
    lastByte := lastByte + 1.U
    cornerFound := false.B
  }
}
