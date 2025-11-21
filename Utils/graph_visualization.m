function graph_visualization(data, results)

%generate a graph with nodes and edges to show the current state of the system.
%we will generate mutiple node columns, and draw edges according to the tables.
%These are the columns:
%Subject|Student|Group|Professor|Classroom|TimeSlot


%data extraction
M1_student_subjects = data.student_subjects;
M2_subject_weekly_sessions = data.subject_hours;
M3_professors_subjects = data.professors_subjects;
M4_professors_workload = data.professors_hours;
M5_rooms_types = data.rooms_types;
M6_Subjects_types = data.subjects_types;
M7_rooms_timeSlots = data.rooms_timeSlots;
M8_professors_availability = data.professors_availability;
M9_classroom_capacity = data.classroom_capacity;
num_subjects = size(M1_student_subjects,2);
num_students = size(M1_student_subjects, 1);
num_rooms = size(M9_classroom_capacity, 1);
num_professors = size(M8_professors_availability, 1);
%results extraction
subject_groups = results.subject_groups;
subjectGroup_professor_id = results.subjectGroup_professor_id;
timetable = results.timetable;
total_number_of_groups = results.total_number_of_groups;



%plot
figure;
hold on;

% Define column positions for different node types
col_positions = [1, 2, 3, 4, 5, 6]; % Subject|Student|Group|Professor|Classroom|TimeSlot
node_spacing = 0.5;

% Plot subjects
for s = 1:num_subjects
    plot(col_positions(1), s * node_spacing, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    text(col_positions(1) - 0.1, s * node_spacing, sprintf('M%d', s), 'HorizontalAlignment', 'right');
end

% Plot students
num_students = min(size(M1_student_subjects, 1));
for st = 1:num_students
    plot(col_positions(2), st * node_spacing, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    text(col_positions(2) - 0.1, st * node_spacing, sprintf('S%d', st), 'HorizontalAlignment', 'right');
    
    % Draw edges from students to subjects
    enrolled_subjects = find(M1_student_subjects(st, :));
    for subj = enrolled_subjects
        plot([col_positions(2), col_positions(1)], [st * node_spacing, subj * node_spacing], 'k-', 'LineWidth', 0.5);
    end
end
% keyboard
% Plot group nodes
for g = 1:total_number_of_groups
    plot(col_positions(3), g * node_spacing, 'mo', 'MarkerSize', 8, 'MarkerFaceColor', 'm');
    text(col_positions(3) - 0.1, g * node_spacing, sprintf('G%d', g), 'HorizontalAlignment', 'right');
end
%plot professor nodes
plot(col_positions(4)*ones(num_professors,1), (1:num_professors)'* node_spacing, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'k');

% Draw edges from groups(3) to students(2) and professors(4)
group_global_counter = 0;
for m = 1:num_subjects
    % keyboard
    for g = 1:length(subject_groups{m})
        group_global_counter = group_global_counter + 1;
        student_ids = subject_groups{m}{g};
        plot([col_positions(2), col_positions(3)], [student_ids * node_spacing, ones(size(student_ids)) * group_global_counter * node_spacing], 'k-', 'LineWidth', 0.5);
        % Draw edges from groups to professors
        professor_id = subjectGroup_professor_id(group_global_counter);
        plot([col_positions(3), col_positions(4)], [group_global_counter * node_spacing, professor_id * node_spacing], 'k-', 'LineWidth', 0.5);
    end
end

% keyboard



% % Plot professors
% num_professors = size(M3_professors_subjects, 1);
% for p = 1:num_professors
%     plot(col_positions(4), p * node_spacing, 'go', 'MarkerSize', 8, 'MarkerFaceColor', 'g');
%     text(col_positions(4) + 0.1, p * node_spacing, sprintf('P%d', p), 'HorizontalAlignment', 'left');
    
%     % Draw edges from professors to subjects they teach
%     taught_subjects = find(M3_professors_subjects(p, :));
%     for subj = taught_subjects
%         plot([col_positions(4), col_positions(1)], [p * node_spacing, subj * node_spacing], 'g-', 'LineWidth', 1);
%     end
% end

% Plot rooms
for c = 1:num_rooms
    plot(col_positions(5), c * node_spacing, 'co', 'MarkerSize', 8, 'MarkerFaceColor', 'c');
    text(col_positions(5) + 0.1, c * node_spacing, sprintf('C%d', c), 'HorizontalAlignment', 'left');
end

% Plot timeslots
num_timeslots = size(M7_rooms_timeSlots, 2);
for t = 1:num_timeslots
    plot(col_positions(6), t * node_spacing, 'yo', 'MarkerSize', 8, 'MarkerFaceColor', 'y');
    text(col_positions(6) + 0.1, t * node_spacing, sprintf('T%d', t), 'HorizontalAlignment', 'left');
end

% Set plot properties
xlim([0.5, 6.5]);
ylim([0, max([num_subjects, num_students, num_groups, num_professors, num_rooms, num_timeslots]) * node_spacing + 0.5]);
xlabel('Entity Types');
ylabel('Entities');
title('Timetable System Graph Visualization');
xticks(col_positions);
xticklabels({'Subject', 'Student', 'Group', 'Professor', 'Classroom', 'TimeSlot'});
grid on;
hold off;
