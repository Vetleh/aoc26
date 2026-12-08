import fs from "node:fs";
fs.readFile(new URL("./input.txt", import.meta.url), "utf8", (err, data) => {
  if (err) {
    console.error(err);
    return;
  }
  let test = data.split("\n");
  let seed = test[0].split(" ")[1];
  let passwordStart = parseInt(test[1].split(": ")[1]);
  let passwordLength = parseInt(test[2].split(": ")[1]);
  let updatedSeed = seed;
  const target = 100000000000000 + passwordStart;
  var sum = 0;
  var row = 0;
  for (let i = 0; i < target; i++) {
    sum += i;
    if (sum > target) {
      row = i;
      break;
    }
  }

  const row_indexed = row - 1;
  const rowEnd = seed.length + (row * (row + 1)) / 2;
  const end = row_indexed + (rowEnd - target) + 1; // exclusive
  for (let i = 0; i < row; i++) {
    if (updatedSeed.length > end) {
      break;
    }
    updatedSeed += updatedSeed
      .substring(i, i + i + 1)
      .split("")
      .reverse()
      .join("");
  }
  const password = updatedSeed
    .substring(end - passwordLength, end)
    .split("")
    .reverse()
    .join("");
  // finn rad, bruk det som offset, profit?
  console.log(password);

  return 0;
});
