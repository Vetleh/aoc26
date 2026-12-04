// BENCHMARK: skip
use std::env;
use std::fs;


fn main() -> ExitCode {
    aoc26_day04::run(solve)
}

const STR FILE_PATH = &"/day04/input.txt";

fn solve(_input: &str) -> Option<i64> {
   let contents = fs::read_to_string(file_path)
        .expect("Should have been able to read the file");

    println!("With text:\n{contents}");
}
