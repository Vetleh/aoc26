package aoc

import java.io.IOException
import java.nio.file.{Files, Path}

object Day03Main {
  def main(args: Array[String]): Unit = {
    val (demo, module): (Boolean, () => PuzzleModule) = args.toList match {
      case List("demo") => (true, () => new StreamDemo())
      case List("1") if Part1.implemented => (false, () => new Part1)
      case List("2") if Part2.implemented => (false, () => new Part2)
      case List(part @ ("1" | "2")) =>
        fail(s"Day 03, part $part (not implemented). Start in day03/chisel/src/main/scala/aoc/Part$part.scala.")
      case _ => fail("Usage: Day03Main <demo|1|2>")
    }

    val defaultInput = if (demo) "day03/chisel/examples/smoke.txt" else "day03/input.txt"
    val root = Path.of(sys.env.getOrElse("AOC_ROOT", "../.."))
    val input = root.resolve(sys.env.get("AOC_INPUT").filter(_.nonEmpty).getOrElse(defaultInput))
    val data = try Files.readAllBytes(input)
    catch {
      case error: IOException => fail(s"Cannot read $input: ${error.getMessage}")
    }
    val words = PuzzleSim.bytes(data) // Swap this for parsed UInt words when useful.
    val maxCycles = sys.env.get("AOC_MAX_CYCLES").filter(_.nonEmpty) match {
      case None => if (args.toList == List("2")) Part2.defaultMaxCycles else PuzzleSim.DefaultMaxCycles
      case Some(value) => value.toLongOption.filter(_ > 0).getOrElse(fail("MAX_CYCLES must be a positive integer"))
    }
    val answer = PuzzleSim.run(module(), words, maxCycles, waves = sys.env.get("AOC_WAVES").contains("1"))
    println(if (demo) s"Demo byte sum: $answer" else answer.toString)
  }

  private def fail(message: String): Nothing = {
    Console.err.println(message)
    sys.exit(1)
  }
}
