package aoc

import chisel3._
import chisel3.simulator.{ChiselSim, HasSimulator, Settings}
import chisel3.testing.HasTestingDirectory
import java.nio.file.Files
import svsim.verilator.Backend.CompilationSettings

object PuzzleSim extends ChiselSim {
  val DefaultMaxCycles = 1000000L

  def bytes(data: Array[Byte]): Iterator[BigInt] = data.iterator.map(b => BigInt(b & 0xff))

  def run(
    dut: => PuzzleModule,
    words: IterableOnce[BigInt],
    maxCycles: Long = DefaultMaxCycles,
    waves: Boolean = false,
  ): BigInt = {
    require(maxCycles > 0, "maxCycles must be positive")
    implicit val directory: HasTestingDirectory = HasTestingDirectory.timestamp
    implicit val simulator: HasSimulator = if (waves) {
      val vcd = CompilationSettings.TraceStyle(CompilationSettings.TraceKind.Vcd)
      HasSimulator.simulators.verilator(verilatorSettings = CompilationSettings.default.withTraceStyle(Some(vcd)))
    } else HasSimulator.default
    val firtoolOpts = if (waves) Array("--preserve-values=named") else Array.empty[String]
    var result = Option.empty[BigInt]
    try {
      simulate(dut, firtoolOpts = firtoolOpts, settings = Settings.default[PuzzleModule].copy(enableWavesAtTimeZero = waves)) { c =>
        val in = c.io.in
        val out = c.io.answer
        var cycles = 0L
        def step(phase: String): Unit = {
          if (cycles >= maxCycles)
            throw new IllegalStateException(s"Simulation reached $maxCycles cycles $phase")
          c.clock.step()
          cycles += 1
        }

        def send(word: BigInt, end: Boolean): Unit = {
          in.bits.data.poke(word.U)
          in.bits.end.poke(end.B)
          in.valid.poke(true.B)
          while (!in.ready.peek().litToBoolean) step("waiting for input ready")
          step("sending input")
        }

        out.ready.poke(false.B)
        words.iterator.foreach(word => send(word, end = false))
        send(0, end = true)
        in.valid.poke(false.B)

        while (!out.valid.peek().litToBoolean) step("waiting for an answer")
        result = Some(out.bits.peek().litValue)
        out.ready.poke(true.B)
        c.clock.step()
      }
    } finally {
      if (waves) {
        val trace = directory.getDirectory.resolve("workdir-verilator/trace.vcd").toAbsolutePath
        if (Files.isRegularFile(trace)) Console.err.println(s"Waveform: $trace")
      }
    }
    result.getOrElse(throw new IllegalStateException("Simulation did not return an answer"))
  }
}
