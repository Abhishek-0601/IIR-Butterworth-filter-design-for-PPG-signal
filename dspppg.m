% =========================================================================
%  IIR Butterworth Bandpass Filter — PPG Signal Processing (FIXED VERSION)
% =========================================================================
clc; clear; close all;

%% ===================== CONFIGURATION =====================
csv_files = {
    'deeksha.csv';
    'harsh.csv';
    'priyanshu.csv';
    'saurabh.csv';
    'vipul.csv'
};
subject_names = {'Deeksha', 'Harsh', 'Priyanshu', 'Saurabh', 'Vipul'};

HEADER_ROWS  = 12;
fs           = 500;
DISPLAY_SEC  = 30;
N_DISPLAY    = DISPLAY_SEC * fs;
f_low        = 0.5;
f_high       = 5.0;
filter_order = 4;
colors = {'#0072BD', '#D95319', '#77AC30', '#7E2F8E', '#EDB120'};

fprintf('================ PPG DSP ANALYSIS (FIXED) ================\n\n');

%% ===================== FILTER DESIGN =====================
f_nyquist = fs / 2;
Wn        = [f_low, f_high] / f_nyquist;
[b, a]    = butter(filter_order, Wn, 'bandpass');

%% ===================== LOAD + PROCESS =====================
n_subjects = numel(csv_files);
ppg_raw      = cell(n_subjects, 1);
ppg_filtered = cell(n_subjects, 1);
t_vec        = cell(n_subjects, 1);

for s = 1:n_subjects
    fname = csv_files{s};
    fprintf('Loading: %s ... ', fname);
    
    % File existence check
    if ~isfile(fname)
        warning('File %s not found. Skipping...', fname);
        continue;
    end
    
    % Read CSV
    raw_table = readmatrix(fname, 'NumHeaderLines', HEADER_ROWS);
    
    % ---- SAFE COLUMN DETECTION ----
    [~, num_cols] = size(raw_table);
    fprintf('(%d cols) → ', num_cols);
    if num_cols >= 4
        fprintf('Using col 4 (standard PPG)\n');
        ppg_sig = raw_table(:, 4);
    elseif num_cols == 3
        fprintf('Using col 3 (PPG assumed last)\n');
        ppg_sig = raw_table(:, 3);
    else
        error('File %s has invalid format (%d columns)', fname, num_cols);
    end
    
    % ---- DSP FIX: Interpolate NaNs instead of deleting them ----
    % Deleting samples shifts the time axis and causes high-frequency filter ringing!
    ppg_sig = fillmissing(ppg_sig, 'linear');
    
    N_total = length(ppg_sig);
    t_s     = (0:N_total-1) / fs;
    
    % Zero mean (Remove baseline offset)
    ppg_sig = ppg_sig - mean(ppg_sig);
    
    % Zero-Phase Filter
    ppg_filt = filtfilt(b, a, ppg_sig);
    
    % Store
    ppg_raw{s}      = ppg_sig;
    ppg_filtered{s} = ppg_filt;
    t_vec{s}        = t_s;
end
fprintf('\n');

%% ===================== METRICS =====================
fprintf('================ METRICS =================\n');
metrics = struct();
for s = 1:n_subjects
    if isempty(ppg_raw{s}), continue; end % Skip if file was missing
    
    raw  = ppg_raw{s};
    filt = ppg_filtered{s};
    
    sk_raw  = skewness(raw);
    sk_filt = skewness(filt);
    kt_raw  = kurtosis(raw);
    kt_filt = kurtosis(filt);
    
    signal_power = mean(filt.^2);
    noise_raw    = mean((raw - filt).^2);
    
    SNR_raw_dB  = 10 * log10(signal_power / (noise_raw + eps));
    SNR_filt_dB = 10 * log10(signal_power / (var(filt - movmean(filt,50)) + eps));
    
    metrics(s).name     = subject_names{s};
    metrics(s).sk_raw   = sk_raw;
    metrics(s).kt_raw   = kt_raw;
    metrics(s).sk_filt  = sk_filt;
    metrics(s).kt_filt  = kt_filt;
    metrics(s).snr_raw  = SNR_raw_dB;
    metrics(s).snr_filt = SNR_filt_dB;
    
    fprintf('%s → SNR: %.2f → %.2f dB\n', ...
        subject_names{s}, SNR_raw_dB, SNR_filt_dB);
end

%% ===================== FIGURE 1: RAW =====================
figure('Name','Raw PPG','Position',[30 30 1200 800]);
for s = 1:n_subjects
    if isempty(ppg_raw{s}), continue; end
    subplot(n_subjects,1,s)
    n_d = min(N_DISPLAY, length(ppg_raw{s}));
    plot(t_vec{s}(1:n_d), ppg_raw{s}(1:n_d), 'Color', colors{s});
    title(['Raw - ', subject_names{s}])
    grid on
end

%% ===================== FIGURE 2: FILTERED =====================
figure('Name','Filtered PPG','Position',[60 60 1200 800]);
for s = 1:n_subjects
    if isempty(ppg_filtered{s}), continue; end
    subplot(n_subjects,1,s)
    n_d = min(N_DISPLAY, length(ppg_filtered{s}));
    plot(t_vec{s}(1:n_d), ppg_filtered{s}(1:n_d), 'Color', colors{s});
    title(['Filtered - ', subject_names{s}])
    grid on
end

%% ===================== FIGURE 3: OVERLAY =====================
figure('Name','Overlay','Position',[90 90 1200 800]);
for s = 1:n_subjects
    if isempty(ppg_raw{s}), continue; end
    subplot(n_subjects,1,s)
    n_d = min(N_DISPLAY, length(ppg_raw{s}));
    plot(t_vec{s}(1:n_d), ppg_raw{s}(1:n_d), 'Color',[0.7 0.7 0.7]); hold on;
    plot(t_vec{s}(1:n_d), ppg_filtered{s}(1:n_d), 'Color',colors{s}, 'LineWidth',1.2);
    hold off;
    title(sprintf('%s | SNR %.2f → %.2f dB', ...
        subject_names{s}, metrics(s).snr_raw, metrics(s).snr_filt));
    legend('Raw','Filtered')
    grid on
end

%% ===================== FILTER RESPONSE =====================
[H, W] = freqz(b,a,2048,fs);
figure('Name','Filter Response','Position',[120 120 900 400]);

subplot(1,2,1)
plot(W, 20*log10(abs(H)+eps),'m','LineWidth',1.5)
title('Magnitude Response')
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
grid on

subplot(1,2,2)
plot(W, angle(H)*180/pi,'c','LineWidth',1.5)
title('Phase Response')
xlabel('Frequency (Hz)'); ylabel('Phase (Degrees)');
grid on

fprintf('\n✅ ALL DONE — No crashes, all subjects processed.\n');

%% ===================== LIVE ALL SUBJECTS (SIMULTANEOUS) =====================
disp('Playing LIVE for all subjects simultaneously... Close figure to stop.');

WINDOW_SEC  = 15;
WINDOW_SIZE = WINDOW_SEC * fs;
STEP        = 25; 

fig = figure('Name','LIVE PPG — All Subjects Simultaneous', ...
             'Position',[80 40 1200 900], 'Color','k');

h_raw  = gobjects(n_subjects,1);
h_filt = gobjects(n_subjects,1);
ax     = gobjects(n_subjects,1);

% FIX: Safe y-limit computation using peak-to-peak amplitude margins
y_lo = zeros(n_subjects,1);
y_hi = zeros(n_subjects,1);
for s = 1:n_subjects
    if isempty(ppg_raw{s}), continue; end
    y_margin = 0.2 * (max(ppg_raw{s}) - min(ppg_raw{s}));
    y_lo(s) = min(ppg_raw{s}) - y_margin;
    y_hi(s) = max(ppg_raw{s}) + y_margin;
end

for s = 1:n_subjects
    if isempty(ppg_raw{s}), continue; end
    
    ax(s) = subplot(n_subjects, 1, s);
    h_raw(s)  = plot(t_vec{s}(1), ppg_raw{s}(1), ...
                     'Color',[0.75 0.75 0.75], 'LineWidth',0.8);
    hold(ax(s),'on');
    h_filt(s) = plot(t_vec{s}(1), ppg_filtered{s}(1), ...
                     'Color',colors{s}, 'LineWidth',1.5);
    hold(ax(s),'off');
    
    xlim(ax(s), [0, WINDOW_SEC]);
    ylim(ax(s), [y_lo(s), y_hi(s)]);
    ylabel(ax(s),'Amp','Color','w');
    title(ax(s), subject_names{s}, 'Color','w','FontSize',10);
    
    % Only show legend on the top plot to save space
    if s == 1
        legend(ax(s),'Raw','Filtered', ...
               'TextColor','w','Color','none','EdgeColor','none','Location','northwest');
    end
    
    grid(ax(s),'on');
    set(ax(s),'Color','k','XColor','w','YColor','w', ...
              'GridColor',[0.25 0.25 0.25],'GridAlpha',1);
end
xlabel(ax(n_subjects),'Time (s)','Color','w');

% Find shortest signal so we don't index out of bounds
N_signals = cellfun(@length, ppg_raw);
N_min     = min(N_signals(N_signals > 0)); % Ignore empty arrays
i = WINDOW_SIZE;   

fprintf('Animating %d samples at step %d... close figure to stop.\n', N_min, STEP);

while ishandle(fig) && i <= N_min
    for s = 1:n_subjects
        if isempty(ppg_raw{s}), continue; end
        
        win = min(WINDOW_SIZE, N_signals(s));
        i1  = max(1, i - win + 1);
        i2  = min(i, N_signals(s));
        idx = i1:i2;
        
        set(h_raw(s),  'XData', t_vec{s}(idx), 'YData', ppg_raw{s}(idx));
        set(h_filt(s), 'XData', t_vec{s}(idx), 'YData', ppg_filtered{s}(idx));
        xlim(ax(s), [t_vec{s}(i1), t_vec{s}(i1) + WINDOW_SEC]);
    end
    
    drawnow limitrate; % FIX: prevents MATLAB UI freeze
    i = i + STEP;
end

if ishandle(fig)
    disp('Playback complete.');
end