ThisBuild / scalaVersion := "2.13.18"
val chiselVersion = "7.17.0"

name := "aoc26-day03"
Compile / run / fork := true
Compile / run / outputStrategy := Some(StdoutOutput)

libraryDependencies += "org.chipsalliance" %% "chisel" % chiselVersion
addCompilerPlugin("org.chipsalliance" % "chisel-plugin" % chiselVersion cross CrossVersion.full)
scalacOptions ++= Seq("-deprecation", "-feature")
