use std::{io, process::ExitCode};

pub fn run(solve: fn(&str) -> Option<i64>) -> ExitCode {
    let input = match io::read_to_string(io::stdin().lock()) {
        Ok(input) => input,
        Err(error) => {
            eprintln!("Couldn't read stdin: {error}");
            return ExitCode::FAILURE;
        }
    };

    match solve(&input) {
        Some(answer) => {
            println!("{answer}");
            ExitCode::SUCCESS
        }
        None => {
            eprintln!("not implemented");
            ExitCode::FAILURE
        }
    }
}
