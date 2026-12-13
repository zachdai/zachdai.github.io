---
title: "What Are Our Priors Worth?"
date: "2026-07-26"
author: "Zach Dai"
blogCategory: "Reading Notes & Thoughts" # "Mathematics" → "Machine Learning" → "Reading Notes & Thoughts" → "Tools"
---

A few days ago, I finally got a masked autoencoder to work. My first attempt was a total bust, with downstream classification and regression hovering right around chance. After digging through the logs to see what changed between the two runs, the culprit turned out to be almost embarrassingly small: the working version added loudness normalization as a preprocessing step. One line of human judgment, written before a single gradient step, was the difference between a useless encoder and a working one.

It sent me down a rabbit hole. In an era where the dominant story is that scale eventually beats expertise, what is our accumulated intuition about how to set up a problem actually worth?

## Why normalization made the difference
It helps to look closely at why loudness normalization mattered so much, because the mechanism drives the whole argument.

An MAE’s objective is raw reconstruction error, usually pixel or amplitude-level MSE over masked patches. That loss function has no idea what you plan to do with the representations later. If loudness varies wildly across your dataset and dominates the reconstruction error, the model will happily spend a huge chunk of its capacity encoding volume. That’s the cheapest way to drive the loss down. Meanwhile, the subtle, fine-grained structure you actually need for your downstream task gets starved of capacity. The information is sitting right there in the data, untouched, simply because the objective isn't pointing at it.

Normalizing loudness removes a noisy, irrelevant variable from the loss surface. With the easy shortcut gone, the model's capacity has nowhere left to go except toward the structure you actually care about. You aren't injecting new information into the network; you're just fixing a mismatch between the proxy objective (reconstruction) and what you really want (a useful representation).

## Two kinds of priors
Whenever people invoke "the bitter lesson" as a blanket claim that human priors are doomed, they tend to flatten two very different things into one.

Priors that make up for missing statistical strength. Early NLP leaned heavily on linguists, relying on hand-built phoneme inventories, morphological rules, and parse grammars because we didn't have the data or compute to let models discover those patterns from scratch. That’s the world behind the old (only half-joking) line that every time you fire a linguist, your model's performance goes up a point. As data and compute scale, these priors become dead weight. A big enough model will find a better representation on its own. Classic feature engineering depreciates because it was always just a temporary stand-in for statistical power that hadn't arrived yet.

Priors that fix a misaligned objective. Loudness normalization doesn't belong in that first bucket. Neither does a choice I made on a different project: instead of forcing a model to learn microphone array geometry end-to-end, I fed the physical coordinates in directly. The manufacturer already gave us the exact measurements, and there’s no prize for making a neural network rediscover a tape measure. Neither of these is a case of "we don't have enough data to learn this." They are cases of "the loss function isn't measuring what we actually care about, so let's step in and fix the target."

This second kind of prior doesn't automatically evaporate as models get bigger. If anything, extra capacity makes a misaligned objective more dangerous. A larger model is simply better at finding and exploiting whatever shortcut the loss leaves open. Scale can answer "what features should I extract?" on its own, but it can't answer "what should I be optimizing for?" That remains a human judgment call, no matter how many parameters you throw at it.

## Where this leaves "auto-research"
I suspect this is also why the current wave of autonomous research agents produces plenty of competent work, yet very little that feels genuinely interesting. Meanwhile, the real breakthroughs, like the "vibe maths" style of doing mathematics in tight back-and-forth loops with an LLM, are still happening right at the human-model collaboration.

It’s not that the models lack raw horsepower. It’s that deciding which question is worth asking and what the objective should actually reward are second-bucket priors. They are alignment calls that scale doesn't automatically solve, because they aren't statistical-strength problems to begin with.

I don't think this means human intuition is safe forever in some romantic, irreplaceable way. More likely, the altitude at which human judgment matters just keeps getting pushed upward. Feature engineering got automated, so our judgment retreated to preprocessing and objective design. If objective design eventually gets absorbed too, and some outer loop learns to pick research directions the way we currently pick a normalization step, human judgment won't vanish. It will just migrate one level higher up the stack, but anyway it's not safe though since human intelligence is somehow limited, and no one knows how far we can move to a higher place.

So what is our experience worth? Probably not much when it comes to guessing which features to extract. Still quite a lot (temporarily) when it comes to deciding what a system should care about in the first place, a job that tends to survive every round of the bitter lesson by moving one floor above wherever the frontier happens to be.