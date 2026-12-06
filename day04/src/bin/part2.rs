use std::io;

fn main() {
    let word: String = io::read_to_string(io::stdin().lock())
    .expect("Should have been able to read stdin")
    .lines()
    .collect();
    
    let mut _smallest_len = 0;

        let length = word.len();
        println!("Length: {length}");


        for n in 1..=length {
            if all_pieces_equal(&word, n){
                _smallest_len += n; 
                break;
            }
        }

        fn all_pieces_equal(s: &str, n: usize) -> bool {
            let bytes = s.as_bytes();

            let piece_len = n;
            let mut is_match = true;
            for index in 0..n {
                    
                let distinct = bytes.chunks(piece_len)
                .filter_map(|chunk| chunk.get(index).copied())
                .filter(|&byte| byte != b'?')
                .collect::<std::collections::HashSet<_>>();
                    
                is_match = distinct.len() <= 1;
                if !is_match { break }
            }
            is_match
        }

    print!("{_smallest_len}");
}
