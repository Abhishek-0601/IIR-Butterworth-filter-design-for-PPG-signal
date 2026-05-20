clear;
clc;

t = 0:0.01:10;

y_step = 1 - exp(-t) - t.*exp(-t);

figure;
plot(t, y_step);
title('Step Response');
xlabel('Time (s)');
ylabel('Output');
grid on;

ramp = t;

y_ramp = t - (1 - exp(-t)) - t.*exp(-t);

figure;
plot(t, ramp, 'b--', t, y_ramp, 'r');
legend('Input (Ramp)', 'Output');
title('Ramp Response');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

iv = y_step(1);
disp('Initial Value:');
disp(iv);

fv = y_step(end);
disp('Final Value:');
disp(fv);