package aoc

import chisel3._

/** A known-good example of framing and backpressure, not an AoC answer. */
class StreamDemo(inputWidth: Int = 8, answerWidth: Int = 64) extends PuzzleModule(inputWidth, answerWidth) {
  val sum = RegInit(0.U(answerWidth.W))
  val done = RegInit(false.B)
  val stalled = RegInit(false.B)
  stalled := !stalled

  io.in.ready := !done && !stalled
  io.answer.valid := done
  io.answer.bits := sum

  when(io.in.fire) {
    when(io.in.bits.end) {
      done := true.B
    }.otherwise {
      sum := sum + io.in.bits.data
    }
  }
  when(io.answer.fire) {
    sum := 0.U
    done := false.B
  }
}
