export function calculateScore(typed, passage, elapsedSeconds) {
  let correct = 0;
  const chars = Array.from(typed), target = Array.from(passage);
  for (let i = 0; i < chars.length; i++) if (chars[i] === target[i]) correct++;
  const incorrect = chars.length - correct, minutes = Math.max(0, elapsedSeconds) / 60;
  const safeMinutes = Math.max(minutes, 1 / 3600);
  return { correct, incorrect, accuracy: chars.length ? Math.round(correct / chars.length * 1000) / 10 : 100, netWpm: Math.round(correct / 5 / safeMinutes * 100) / 100, rawWpm: Math.round(chars.length / 5 / safeMinutes * 100) / 100 };
}
