%% EEEM030 Assignment 1 - Linear Predictive Speech Synthesizer
% This MATLAB file contains codes that first shows steps of the synthesis
% of the vowels from "heed". After will show codes that compare different segment
% lengths and AR model orders

% 1. Load Audio and Fetching Sampling Frequency

% Female audio of heed, fx gives us a sequence of amplitude values of the waveform, ffs gives us the sampling frequency of the audio
[fx, ffs] = audioread(['heed_f.wav']); 
sound (fx, ffs); 
[mx, mfs] = audioread(['heed_m.wav']); % Male audio of heed
sound (mx, mfs);

fprintf('Female Sampling Frequency: %d Hz', ffs) %% Fetching the sampling frequency
fprintf('Male Sampling Frequency: %d Hz', mfs)

%% 2. Visualizing audio waveform and plotting spectrogram. Analysis for segment extraction

% Visualize the entire waveform Female
figure;
subplot(2,1,1);
time = (0:length(fx)-1) / ffs; % Dividing the number of samples by the sampling frequency, which will give us the time length of the audio file
plot(time, fx); % Plotting the amplitude values (fx) against time
xlabel('Time (s)');
ylabel('Amplitude');
title('Full waveform Female');
grid on;

% Look at the spectrogram to see formant structure over time
subplot(2,1,2);
spectrogram(fx, 256, 250, 256, ffs, 'yaxis'); % Compute the spectrogram with 256-sample window, 250-sample overlap, 256-point FFT
title('Spectrogram');


% Visualize the entire waveform Male
figure;
subplot(2,1,1);
time = (0:length(mx)-1) / mfs;
plot(time, mx);
xlabel('Time (s)');
ylabel('Amplitude');
title('Full waveform Male');
grid on;

subplot(2,1,2);
spectrogram(mx, 256, 250, 256, mfs, 'yaxis');
title('Spectrogram');



%% 3. Cutting the quasi-stationary segment out Female

duration = 0.1; % Taking 100ms segments from female and male

start_time = 0.12; % From 0.12s is where the audio start stablising 
start_sample = round(start_time * ffs); % Converts start time in seconds into a sample index
end_sample = start_sample + round(duration * ffs); % The segment ends after 100ms of duration
female_segment = fx(start_sample:end_sample); % Cut the segment out from fx

%Plotting the segment as Amplitude vs Time to visualize
t = (0:length(female_segment)-1)/ffs; 
figure;
plot(t, female_segment);
xlabel('Time (s)');
ylabel('Amplitude');
title('100ms segment Female');


% Cutting the quasi-stationary segment out Male

start_time = 0.08; % From 0.08s is where the audio start stablising
start_sample = round(start_time * mfs); % Converts start time in seconds into a sample index
end_sample = start_sample + round(duration * mfs); % The segment ends after 100ms of duration
male_segment = mx(start_sample:end_sample);

t = (0:length(male_segment)-1)/mfs;
figure;
plot(t, male_segment);
xlabel('Time (s)');
ylabel('Amplitude');
title('100ms segment Male');


%% 4. A visualization of the Autocorrelation function for the vowel segments

[r, lags] = xcorr(female_segment, 'coeff'); % Female, xcorr function gives the autocorrealtion of the segment
figure;
plot(lags, r);
xlabel('Lag samples');
ylabel('Autocorrelation');
title('Autocorrelation Function Female');
grid on;

[r, lags] = xcorr(male_segment, 'coeff'); % Male
figure;
plot(lags, r);
xlabel('Lag samples');
ylabel('Autocorrelation');
title('Autocorrelation Function Male');
grid on;

%% 5. A function to find the fundamental frequencies F0

[r, lags] = xcorr(female_segment, 'coeff'); % Computing the autocorrelation for the female segment
r = r(lags >= 0); % Since there are positive and negative lags, we only need to keep the positive lags
lags = lags(lags >= 0);

[pk, locs] = findpeaks(r); % We use findpeaks to get the peaks in the autocorrelation
pk(1) = []; % pk(1) is always the zero-lag peak at lag = 0, so we want to ignore it
locs(1) = [];

% Afterwards, we find the lag of the first strongest peak
[~, idx] = max(pk);             % highest correlation peak after 0
fpitch_period = lags(locs(idx)); % We get its pitch period which is the samples between peaks
fF0 = ffs / fpitch_period; % Convert to fundamental frequency (Hz)

% Repeat for the male segment
[r, lags] = xcorr(male_segment, 'coeff'); 
r = r(lags >= 0); 
lags = lags(lags >= 0);
[pk, locs] = findpeaks(r); 
pk(1) = []; 
locs(1) = [];
[~, idx] = max(pk);             
mpitch_period = lags(locs(idx)); 
mF0 = mfs / mpitch_period; 

fprintf('Estimated Female Pitch_period = %.2f samples\n', fpitch_period);
fprintf('Estimated Female F0 = %.2f Hz\n', fF0);
fprintf('Estimated Male Pitch_period = %.2f samples\n', mpitch_period);
fprintf('Estimated Male F0 = %.2f Hz\n', mF0);




%% 6. Generating the periodic impulse train Female

duration = 1; % 1 second periodic train

num_samples = duration * ffs; % The number of samples equal to 1 second times the sampling frequency
female_impulse_train = zeros(num_samples, 1);
period_samples = round(ffs/fF0); % Samples per period by dividing sampling frequency by fundamental frequency
female_impulse_train(1:period_samples:end) = 1; %Unit amplitude impulses

t = (0:num_samples-1)/ffs; % Time vector in seconds

figure;
plot(t, female_impulse_train, 'b', 'Linewidth', 1.2);
xlim([0 0.2]);
ylim([-0.1 1.2]);
xlabel('Time (s)');
ylabel('Amplitude');
title('Female Periodic Impulse Train (zoomed in)');
grid on;


% Generating the periodic impulse train Male

num_samples = duration * mfs;
male_impulse_train = zeros(num_samples, 1);
period_samples = round(mfs/mF0); % Samples per period
male_impulse_train(1:period_samples:end) = 1; %Unit amplitude impulses

t = (0:num_samples-1)/mfs; % Time vector in seconds

figure;
plot(t, male_impulse_train, 'b', 'Linewidth', 1.2);
xlim([0 0.2]);
ylim([-0.1 1.2]);
xlabel('Time (s)');
ylabel('Amplitude');
title('Male Periodic Impulse Train (zoomed in)');
grid on;

%% 7. Compute LPC filter, plotting LPC filter over FFT spectrum of FFT of vowel segments

% Female
p = 18; % Shown later why p order 18 is chosen
[fa, E] = lpc(female_segment, p); % lpc() function which will give us the a coefficients and E which is predictive error power
disp("Female a coefficients");
disp(fa.');
fprintf('Prediction error power E: %.5f\n', E);

% Plot LPC spectrum vs original
[H, f] = freqz(1, fa, 2048, ffs);

% Plotting LPC spectral envelope over the original vowel segment FFT
% spectrum for comparison
figure;
% Original spectrum
segment_fft = fft(female_segment, 2048);
freq_axis = (0:length(segment_fft)-1) * ffs / length(segment_fft);

% Convert magnitude to dB scale (20*log10) since FFT gives linear
% amplitude and we perceive loudness logarithmically. AdB​=10×log10​(A2)=20×log10​(A)
plot(freq_axis(1:1024), 20*log10(abs(segment_fft(1:1024))), 'b');
hold on;

% LPC spectrum
plot(f, 20*log10(abs(H)), 'r', 'LineWidth', 2);
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
grid on;
legend('Original FFT', 'LPC Model');
title('Female Best LPC fit, p = 18')


% Male
p = 24;
[ma, E] = lpc(male_segment, p);
disp("Male a coeffcients")
disp(ma.');
fprintf('Prediction error power E: %.5f\n', E);

% Plot LPC spectrum vs original
[H, f] = freqz(1, ma, 2048, mfs);
    
figure;
% Original spectrum
segment_fft = fft(male_segment, 2048);
freq_axis = (0:length(segment_fft)-1) * mfs / length(segment_fft);
plot(freq_axis(1:1024), 20*log10(abs(segment_fft(1:1024))), 'b');
hold on;

% LPC spectrum
plot(f, 20*log10(abs(H)), 'r', 'LineWidth', 2);
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
grid on;
legend('Original FFT', 'LPC Model');
title('Male Best LPC fit, p = 24')

%% 8. Synthesis of vowels

y = filter(1, fa, female_impulse_train); % Passing the periodic impulse train through our LPC filter
sound(y, ffs); % Can listen through MATLAB but recommend to listen in an external audio player for clarity
audiowrite("female_synthesized_vowel_18.wav", y, ffs, 'BitsPerSample', 32); % Save to a audio file 
% "female_synthesized_vowel_18.wav" in 32 bits for better quality

%% Male

y = filter(1, ma, male_impulse_train);
sound(y, mfs);
audiowrite("male_synthesized_vowel_24.wav", y, mfs, 'BitsPerSample', 32); % Saved as 32 Bits for better audio quality


%% 9. Analysis and Comparing segment lengths and AR Model Orders p

% Analysing the spectrum of the original speech segment, the fft of the original speech segment Female and Male
% While comparing different segment lengths using for loop

start_time = 0.12; % Female start time
durations = [0.02 0.05 0.1]; 

for i = 1:length(durations)
    duration = durations(i);
    start_sample = round(start_time * ffs);
    end_sample = start_sample + round(duration * ffs);
    female_segment = fx(start_sample:end_sample);

    figure; % Plotting the FFT of the segment
    segment_fft = fft(female_segment, 2048); % Computing the FFT of the segment
    freq_axis = (0:length(segment_fft)-1)* ffs / length(segment_fft);
    plot(freq_axis(1:1024), 20*log10(abs(segment_fft(1:1024))), 'b');
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    grid on;
    legend('Original Speech FFT');
    title(sprintf('Female Spectra | Segment Length = %.0f ms', duration*1000));
end
 
start_time = 0.08 % Male start time
durations = [0.02 0.05 0.1];

for i = 1:length(durations)
    duration = durations(i);
    start_sample = round(start_time * mfs);
    end_sample = start_sample + round(duration * mfs);
    male_segment = mx(start_sample:end_sample);

    figure;
    segment_fft = fft(male_segment, 2048);
    freq_axis = (0:length(segment_fft)-1)* mfs / length(segment_fft);
    plot(freq_axis(1:1024), 20*log10(abs(segment_fft(1:1024))), 'b');
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    grid on;
    legend('Original Speech FFT');
    title(sprintf('Male Spectra | Segment Length = %.0f ms', duration*1000));
end

%% Female AR Model Comparison

orders = [16 17 18 19 20 24 32];
for k = 1:numel(orders)
    p = orders(k);
    [a, E] = lpc(female_segment, p);

    % LPC spectrum
    [H, f] = freqz(1, a, 2048, ffs);
    
    % Original spectrum
    segment_fft = fft(female_segment, 2048);
    freq_axis = (0:length(segment_fft)-1) * ffs / length(segment_fft);
    
    % Plots
    figure;

    plot(freq_axis(1:1024), 20*log10(abs(segment_fft(1:1024))), 'b');
    hold on;
    % LPC spectrum
    plot(f, 20*log10(abs(H)), 'r', 'LineWidth', 2);
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    grid on;
    legend('Original FFT', 'LPC Model');
    title('Female LPC p =', orders(k))
    fprintf('Order: %.f\n', p);

    % Use Roots function to get formant frequencies
    rts  = roots(a);
    rts  = rts(imag(rts) > 0); % We only need 1 root value from the complex pair

    % Each root is a complex number: r ​= a + jb
    % atan2(b,a) computes θ = atan2(imag(r), real(r))
    % Therefore to get the angles:
    ang  = atan2(imag(rts), real(rts)); % Compute angle (in radians) of each complex root, representing formant resonance frequency
    F    = sort(ang * (ffs/(2*pi)));  % Convert the angles from radians to frequencies in Hz. F = (θ/2π)× fs​​   
    % Displaying the LPC polynomial a coefficients in frequencies
    [F_sorted, idx] = sort(F);
    disp(table(F_sorted(1:min(5,end)).', 'VariableNames', {'Freq_Hz'}));
end



%% Male AR comparison

orders = [16 20 22 24 26 32];
for k = 1:numel(orders)
    p = orders(k);
    [a, E] = lpc(male_segment, p);
    
    % Plot LPC spectrum vs original
    [H, f] = freqz(1, a, 2048, mfs);
    
    figure;
    % Original spectrum
    segment_fft = fft(male_segment, 2048);
    freq_axis = (0:length(segment_fft)-1) * mfs / length(segment_fft);
    plot(freq_axis(1:1024), 20*log10(abs(segment_fft(1:1024))), 'b');
    hold on;
    
    % LPC spectrum
    plot(f, 20*log10(abs(H)), 'r', 'LineWidth', 2);
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    grid on;
    legend('Original FFT', 'LPC Model');
    title('Male LPC p =', orders(k))
    fprintf('Order: %.f\n', p);

    rts  = roots(a);
    rts  = rts(imag(rts) > 0); % We only need 1 root value from the complex pair
    ang  = atan2(imag(rts), real(rts));
    F    = sort(ang * (mfs/(2*pi)));  
    [F_sorted, idx] = sort(F);
    disp(table(F_sorted(1:min(5,end)).', 'VariableNames', {'Freq_Hz'}));
end


