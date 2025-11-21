clear
close all
clc
addpath('./Utils')

rand("seed", 42);   

N_E = 20; %students
N_M = 9;  %subjects
N_P = 5;  %professors
N_A = 3;  %rooms
N_T = 20; %timeslots week days*hours/day?

N_types = 2;  %classroom types
subject_hours_per_week = [2,6]; %min and max weekly hours per subject
subjects_per_student = [2,5]; %min and max subjects per student
subjects_per_professor = [3,5]; %min and max subjects per professor
professor_work_load = [2,5]; %min and max weekly hours per professor
classroom_capacity_range = [10 10];
data = generate_random_timetable(N_E, N_M, N_P, N_A, N_T, N_types,subjects_per_student,subject_hours_per_week,...
    subjects_per_professor,professor_work_load,classroom_capacity_range);

valid = check_data_validity(data);
if ~valid
    disp("There are inconsistencies in the generated data according to -check_data_validity-");
else
    disp("The generated 'timetable' problem passed all the basics checks in -check_data_validity-!");
end

%naive guess?
results = naive_timetable_guess(data);

%plot the results
figure(1);clf;hold on
graph_visualization(data,results)



