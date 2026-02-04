% Parameters
fs    = 10000;        % Hz
N     = 20000;
t     = (0:N-1)/fs;
rng(0);

% Input signal
f_sig = 50;
x = sin(2*pi*f_sig*t) + 0.5*randn(1,N);

% Comb filter
D = fs/50;            % comb > 50, 100 ... Hz
b = [1 zeros(1,D-1) -1];
a = 1;
y = filter(b,a,x);

% Time plots
idx = 1:round(0.2*fs);

figure;
subplot(2,1,1);
plot(t(idx), x(idx));
title('Input signal');
xlabel('Time [s]'); grid on;

subplot(2,1,2);
plot(t(idx), y(idx));
title('Comb filter output');
xlabel('Time [s]'); grid on;

% Freq
[H,f] = freqz(b,a,8192,fs);

figure;
plot(f,20*log10(abs(H)+1e-12),'k','LineWidth',1.5);
xlim([0 500]);
ylim([-60 10]);
grid on;
title('Comb filter frequency response H(f)');
xlabel('Frequency [Hz]');
ylabel('Magnitude [dB]');

% FFT
X = fft(x.*hann(length(x))',16384);
Y = fft(y.*hann(length(y))',16384);

f2 = (0:8191)*(fs/16384);

figure;
plot(f2,20*log10(abs(X(1:8192))+1e-12)); hold on;
plot(f2,20*log10(abs(Y(1:8192))+1e-12));
xlim([0 500]);
grid on;
legend('Input spectrum','Output spectrum');
title('Signal spectra (for intuition only)');
xlabel('Frequency [Hz]');
ylabel('Magnitude [dB]');

SAMPLE_BITS = 16;
scale = 2^(SAMPLE_BITS-1)-1;

x_q = round(x * scale);
x_q = max(min(x_q, scale), -scale);   % clip

writematrix(x_q(:), 'input_signal.txt');
