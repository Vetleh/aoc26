import fs from "node:fs";
fs.readFile(new URL("./input.txt", import.meta.url), "utf8", (_, data) => {
  let dataArray = data.split("\n");
  let seed = dataArray[0].split(" ")[1];
  let passwordStart = parseInt(dataArray[1].split(": ")[1]);
  let passwordLength = parseInt(dataArray[2].split(": ")[1]);
  let requiredLength = passwordStart + passwordLength;
  let updatedSeed = seed;
  for (let i = 0; i < requiredLength; i++) {
    if (updatedSeed.length > requiredLength) {
      break;
    }
    updatedSeed += updatedSeed
      .substring(i, i + i + 1)
      .split("")
      .reverse()
      .join("");
  }
  console.log(updatedSeed.substring(passwordStart - 1, requiredLength - 1));
});

