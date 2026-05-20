clear;
clc;

t = 0:0.01:10;

% --------------------------
% SYSTEM 1 (Simplified TF)
% --------------------------
num1 = 1;
den1 = [1 6 11 6];   % approx combined poles

y1 = step_response(num1, den1, t);

figure;
plot(t, y1);
title('Step Response - System 1');
xlabel('Time (s)');
ylabel('Output');
grid on;

p1 = roots(den1);
disp('Poles of System 1:');
disp(p1);

% --------------------------
% SYSTEM 2
% --------------------------
num2 = 1;
den2 = [1 7 14 8];   % approximate

y2 = step_response(num2, den2, t);

figure;
plot(t, y2);
title('Step Response - System 2');
grid on;

p2 = roots(den2);
disp('Poles of System 2:');
disp(p2);

% --------------------------
% SYSTEM 3
% --------------------------
num3 = 4;
den3 = [1 2 0];   % from 1/s structure

y3 = step_response(num3, den3, t);

figure;
plot(t, y3);
title('Step Response - System 3');
grid on;

p3 = roots(den3);
disp('Poles of System 3:');
disp(p3);

% --------------------------
% SYSTEM 4 (Exercise)
% --------------------------
num4 = 10;
den4 = conv([1 1],[1 2]) + [0 0 10];

y4 = step_response(num4, den4, t);

figure;
plot(t, y4);
title('Step Response - Exercise System');
grid on;

p4 = roots(den4);
disp('Poles of System 4:');
disp(p4);

if all(real(p4) < 0)
    disp('System is STABLE');
else
    disp('System is UNSTABLE');
end


% --------------------------
% FUNCTION: Step Response
% --------------------------
function y = step_response(num, den, t)

    n = length(den) - 1;
    x = zeros(n,1);
    y = zeros(size(t));
    dt = t(2) - t(1);

    for i = 1:length(t)
        u = 1;

        dx = zeros(n,1);
        dx(1) = -den(2)*x(1) - den(3)*x(2) - den(end)*x(end) + u;
        for k = 2:n
            dx(k) = x(k-1);
        end

        x = x + dx*dt;
        y(i) = x(1);
    end
end