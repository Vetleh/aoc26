
use std::io;

fn main() {
    let contents = io::read_to_string(io::stdin().lock())
    .expect("Should have been able to read stdin");
    
    let mut _smallest_len = 0;

    for word in contents.lines() {
        let length = word.len();

        for n in 1..=length {
            if all_pieces_equal(word, n){
                _smallest_len += n; 
                break;
            }
        }

        fn all_pieces_equal(s: &str, n: usize) -> bool {
            let bytes = s.as_bytes();

            let piece_len = n;
            // Should I write manual compare
            // if question mark in the chunk, go thorugh all the other cunks on those
            // indexes and check if they have any characters, if they do use that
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

    }
    print!("{_smallest_len}");
}
