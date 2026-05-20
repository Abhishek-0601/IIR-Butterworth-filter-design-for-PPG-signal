s = tf('s');

G1 = 2/(s+1);
G2 = 3/(s+2);
G3 = 4/(s+3);
G4 = 1;
G5 = 5/(s+4);
H1 = 1;
H2 = 0.5;
H3 = 1;

inner = feedback(G3, G4);
fwd = series(series(series(G1, G2), inner), G5);
T = feedback(fwd, H1, -1);
T = feedback(T, H2, -1);
T = feedback(T, -H3, -1);

[num, den] = tfdata(T, 'v');

disp('Characteristic Equation Coefficients:');
disp(den);

disp('Routh-Hurwitz Stability Analysis:');
p = roots(den);
disp('Roots of characteristic equation:');
disp(p);

if all(real(p) < 0)
    disp('System is STABLE');
elseif any(real(p) > 0)
    disp('System is UNSTABLE');
else
    disp('System is MARGINALLY STABLE');
end

t = 0:0.01:10;

figure;
step(T, t);
title('Unit Step Response');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

ramp = t;
[y_ramp, t_out] = lsim(T, ramp, t);
figure;
plot(t, ramp, 'b--', t_out, y_ramp, 'r-');
legend('Ramp Input', 'System Output');
title('Ramp Response');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;
