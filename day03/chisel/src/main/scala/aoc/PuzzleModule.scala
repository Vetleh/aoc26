package aoc

import chisel3._
import chisel3.util.Decoupled

class InputBeat(width: Int) extends Bundle {
  val data = UInt(width.W)
  val end = Bool() // A separate EOF beat; ignore data when end is high.
}

class PuzzleIO(inputWidth: Int, answerWidth: Int) extends Bundle {
  val in = Flipped(Decoupled(new InputBeat(inputWidth)))
  val answer = Decoupled(UInt(answerWidth.W))
}

abstract class PuzzleModule(inputWidth: Int = 8, answerWidth: Int = 64) extends Module {
  val io = IO(new PuzzleIO(inputWidth, answerWidth))
}
