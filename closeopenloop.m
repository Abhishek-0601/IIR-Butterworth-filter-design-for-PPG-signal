s = tf('s');

G = 10 / (s*(s+2));
T = feedback(G, 1);

% Step response
t = 0:0.01:6;
figure;
step(T, t);
title('Closed-Loop Step Response');
xlabel('Time (s)');
ylabel('Output');
grid on;

% Ramp response
t2 = 0:0.01:10;
ramp_input = t2;
[y, t_out] = lsim(T, ramp_input, t2);

figure;
plot(t2, ramp_input, 'b--', t_out, y, 'r-');
legend('Input (Ramp)', 'Output');
title('Ramp Response of Closed-Loop System');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

% ===============================
% Initial and Final Value (Correct)
% ===============================

Y = T / s;   % Laplace output for step input

% Initial value
iv = dcgain(s * Y);   % s → ∞ handled automatically
disp('Initial Value:');
disp(iv);

% Final value
fv = dcgain(T);   % for unity feedback step response
disp('Final Value:');
disp(fv);