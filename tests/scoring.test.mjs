import test from 'node:test';
import assert from 'node:assert/strict';
import { calculateScore } from '../lib/scoring.mjs';
test('standard WPM uses five characters per word',()=>assert.deepEqual(calculateScore('hello','hello',60),{correct:5,incorrect:0,accuracy:100,netWpm:1,rawWpm:1}));
test('mistakes reduce accuracy and net speed',()=>assert.deepEqual(calculateScore('abXde','abcde',60),{correct:4,incorrect:1,accuracy:80,netWpm:.8,rawWpm:1}));
test('extra characters count as incorrect',()=>assert.equal(calculateScore('abcdef','abcde',60).incorrect,1));
test('empty input has zero speed and neutral starting accuracy',()=>assert.deepEqual(calculateScore('','abcde',0),{correct:0,incorrect:0,accuracy:100,netWpm:0,rawWpm:0}));
