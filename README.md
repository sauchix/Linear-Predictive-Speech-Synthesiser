## Linear-Predictive-Speech-Synthesiser

## Link to report PDF

[Linear-Predictive-Speech-Synthesiser (PDF)](Linear%20Predictive%20Speech%20Synthesiser.pdf)

## README

In the source-filter theory, speech production is described to be a two-stage process: A) the
generation of the excitation signal through periodic glottal vibrations. B) Our vocal tract
“filter” shapes the spectral structure of these sounds, where the corresponding frequency
components are amplified, while the others diminished. (Oxford Research Linguistics, 2020
[1])
The source-filter model:
𝑠(𝑛)=𝑢(𝑛)∗ℎ(𝑛)
Where:
- s(n) = speech signal,
- u(n) = glottal excitation
- h(n) = vocal tract transfer function
In this report I have analysed one male and one female voiced vowel and synthesized the
vowel sounds using the source-filter model implemented through linear predictive coding
(LPC). A periodic impulse train with the estimated fundamental frequency is passed through
this filter, to generate the synthetic vowels.
I compared different AR model orders and segment lengths to find the best LPC fit to the
vowel formant structures and explored how the frequency response properties of LPC filters
affect the spectral characteristics in our vowel quality and features. The synthesis result is
assessed both objectively through spectral comparison and subjectively through perceptual
assessment.
