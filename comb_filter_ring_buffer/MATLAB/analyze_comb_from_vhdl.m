function analyze_comb_from_vhdl_raw(x, y, fs, DELAY)
% x     - input samples (vector)
% y     - raw output samples from VHDL (vector)
% fs    - sampling frequency [Hz]
% DELAY - comb delay (samples) [only for annotation]

x = double(x(:));
y = double(y(:));

N = min(length(x), length(y));
x = x(1:N);
y = y(1:N);

%% 1. TIME DOMAIN
K = min(400, N);

figure('Name','Time domain');
subplot(2,1,1);
plot(x(1:K),'b');
grid on;
title('Input x[n]');

subplot(2,1,2);
plot(y(1:K),'r');
grid on;
title('VHDL output y[n]');

sgtitle(sprintf('Time domain (DELAY = %d samples)', DELAY));

%% 2. FFT INPUT
x_fft = x - mean(x);

Nfft = max(16384, 2^nextpow2(N));
win  = hann(N,'periodic');

X = fft(x_fft .* win, Nfft) / sum(win);
f = (0:Nfft/2) * fs/Nfft;

figure('Name','FFT INPUT');
plot(f,20*log10(abs(X(1:Nfft/2+1))+1e-12),'b');
xlim([0 400]);
grid on;
title('FFT of INPUT signal');
xlabel('Frequency [Hz]');
ylabel('Magnitude [dB]');

%% 3. FFT OUTPUT
y_fft = y - mean(y);

Y = fft(y_fft .* win, Nfft) / sum(win);

figure('Name','FFT OUTPUT');
plot(f,20*log10(abs(Y(1:Nfft/2+1))+1e-12),'r');
xlim([0 400]);
grid on;
title('FFT of VHDL output');
xlabel('Frequency [Hz]');
ylabel('Magnitude [dB]');

end
