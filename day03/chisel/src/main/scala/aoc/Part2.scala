package aoc

import chisel3._
import chisel3.util.Enum

object Part2 {
  val implemented = true // Set to true once the RTL is ready.
  val defaultMaxCycles = 4_000_000L
}

class Part2 extends PuzzleModule {
  val width: Int = 8
  val x = RegInit(0.U(16.W))
  val y = RegInit(0.U(16.W))
  val lastByte = RegInit(0.U(64.W))
  val done = RegInit(false.B)
  val address = RegInit(0.U(16.W))
  val isRead = RegInit(false.B)

  io.in.ready := !isRead
  io.answer.valid := done
  io.answer.bits := lastByte

  val treeCapacity = 2048
  val mem = SyncReadMem(treeCapacity, Vec(2, UInt(width.W)))
  val gridSize = 1 << width
  val rows = SyncReadMem(gridSize, Vec(2, UInt(16.W)))
  val rowStart = RegInit(0.U(16.W))

  when(io.in.fire) {
    val end = io.in.bits.end
    val newline = io.in.bits.data === 10.U
    when(Mux(end, x =/= 0.U, newline)) {
      rows.write(y(width - 1, 0), VecInit(rowStart, address))
      rowStart := address
      y := y + 1.U
    }
    when(end) {
      isRead := true.B
    }.otherwise {
      when(io.in.bits.data === 35.U) {
        mem.write(address, VecInit(x, y))
        address := address + 1.U
      }
      x := x + 1.U
      when(newline) {
        x := 0.U
      }
    }
  }

  val i = RegInit(0.U(16.W))
  val j = RegInit(1.U(16.W))
  val k = RegInit(0.U(16.W))
  val l = RegInit(0.U(16.W))
  val kEnd = Reg(UInt(16.W))
  val lEnd = Reg(UInt(16.W))
  val kTargetX = Reg(UInt(width.W))
  val lTargetX = Reg(UInt(width.W))

  val pairs :: rowBounds :: scanK :: scanL :: Nil = Enum(4)
  val state = RegInit(pairs)
  val readPair = Wire(Bool())
  val iVal = mem.read(i, readPair)
  val jVal = mem.read(j, readPair)
  val pairValid = RegNext(readPair, false.B)

  val dx = jVal(0).zext - iVal(0).zext
  val dy = jVal(1).zext - iVal(1).zext
  val turnX = Mux(dx > 0.S, -dy, dy)
  val turnY = Mux(dx > 0.S, dx, -dx)
  val kX = iVal(0).zext +& turnX
  val kY = iVal(1).zext +& turnY
  val lX = jVal(0).zext +& turnX
  val lY = jVal(1).zext +& turnY
  val kAfterJ = (kY > jVal(1).zext) || ((kY === jVal(1).zext) && (kX > jVal(0).zext))

  def inGrid(col: SInt, row: SInt): Bool =
    (col >= 0.S) && (col < gridSize.S) && (row >= 0.S) && (row < y.zext)

  val lookup = (state === pairs) && pairValid && (dx =/= 0.S) && kAfterJ &&
    inGrid(kX, kY) && inGrid(lX, lY)
  val kRow = rows.read(kY.asUInt(width - 1, 0), lookup)
  val lRow = rows.read(lY.asUInt(width - 1, 0), lookup)
  readPair := isRead && !done && (state === pairs) && (j < address) && !lookup

  val readK = (state === scanK) && (k < kEnd)
  val readL = (state === scanL) && (l < lEnd)
  val kVal = mem.read(k, readK)
  val lVal = mem.read(l, readL)
  val kValid = RegNext(readK, false.B)
  val lValid = RegNext(readL, false.B)

  when(isRead && !done) {
    when(state === pairs) {
      when(lookup) {
        kTargetX := kX.asUInt(width - 1, 0)
        lTargetX := lX.asUInt(width - 1, 0)
        state := rowBounds
      }.elsewhen(readPair) {
        when(j + 1.U < address) {
          j := j + 1.U
        }.otherwise {
          j := i + 2.U
          i := i + 1.U
        }
      }.elsewhen(!pairValid) {
        done := true.B
      }
    }.elsewhen(state === rowBounds) {
      k := kRow(0)
      kEnd := kRow(1)
      l := lRow(0)
      lEnd := lRow(1)
      state := scanK
    }.elsewhen(state === scanK) {
      when(kValid && (kVal(0) >= kTargetX)) {
        state := Mux(kVal(0) === kTargetX, scanL, pairs)
      }.elsewhen(readK) {
        k := k + 1.U
      }.elsewhen(!kValid) {
        state := pairs
      }
    }.otherwise {
      when(lValid && (lVal(0) >= lTargetX)) {
        when(lVal(0) === lTargetX) {
          lastByte := lastByte + 1.U
        }
        state := pairs
      }.elsewhen(readL) {
        l := l + 1.U
      }.elsewhen(!lValid) {
        state := pairs
      }
    }
  }
}
