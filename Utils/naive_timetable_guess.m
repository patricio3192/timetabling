function results = naive_room_timeSlot_globalIDs_vs_group_globalIDs_guess(data)

% data extraction
M1_student_subjects = data.studentIDs_vs_subjectIDs;
M2_subject_weekly_sessions = data.subjectIDs_vs_number_of_weekly_sessions;
M3_professors_subjects = data.professorsIDs_vs_subjectIDs;
M4_professors_workload = data.professorsIDs_vs_number_of_max_weekly_sessions;
M5_rooms_types = data.roomIDs_vs_types;
M6_Subjects_types = data.subjectIDs_vs_types;
M7_rooms_timeSlots = data.roomIDs_vs_timeSlots;
M8_professors_availability = data.professorsIDs_vs_professor_timeSlots_availability;
M9_classroom_capacity = data.roomIDs_vs_capacity;
num_subjects = size(M1_student_subjects,2);

%heuristic. FIXME?
recommended_group_size = min(M9_classroom_capacity);

%1. This part provides with the first part of the solution, the table subject, group student.
subject_vs_groups_global_id = zeros(num_subjects,2);
subject_groups = cell(num_subjects,1);
%loop through subjects, get number of students, divide them into groups
total_number_of_groups = 0;
for s = 1:num_subjects
    % get student ids for subject s
    student_ids = find(M1_student_subjects(:,s));
    % student_ids = M1_student_subjects(:,s)(student_ids);
    num_students = length(student_ids);

    %if the group size is larger than the recommended size, divide it in to multiples of 5 plus the reminder
    num_subject_groups = max(1, floor(num_students/recommended_group_size));
    subject_vs_groups_global_id(s,:) = [total_number_of_groups+1, total_number_of_groups+num_subject_groups];
    
    total_number_of_groups = total_number_of_groups + num_subject_groups;

    %shuffle student ids and assign sequencially to a group
    student_ids = student_ids(randperm(length(student_ids)));
    % keyboard
    for g = 1:num_subject_groups

        if g == num_subject_groups
            upper_limit = num_students;
        else
            upper_limit = g*recommended_group_size;
        end

        group_ids = student_ids((g-1)*recommended_group_size+1:upper_limit);
        subject_groups{s}{g} = group_ids;
    end

end


%2. Professor-subject-group table.
subjectGroup_professor_id = zeros(total_number_of_groups,1);
group_global_counter = 0;
total_teaching_sessions = 0;
teaching_sessions_global_id = zeros(total_number_of_groups,2);%lower and upper bounds for each group
group_globalIDs_vs_group_size = zeros(total_number_of_groups,1);
for s = 1:num_subjects
    professor_ids = find(M3_professors_subjects(:,s));
    for g = 1:length(subject_groups{s})
        group_global_counter = group_global_counter + 1;
        subjectGroup_professor_id(group_global_counter) = professor_ids(randi(length(professor_ids)));
        teaching_sessions_global_id(group_global_counter,:) = [total_teaching_sessions+1, total_teaching_sessions+M2_subject_weekly_sessions(s)];
        total_teaching_sessions = total_teaching_sessions + M2_subject_weekly_sessions(s);

        group_globalIDs_vs_group_size(group_global_counter) = length(subject_groups{s}{g});
    end
end


%3. Randomly assign slots from the room_timeSlot_globalIDs_vs_group_globalIDs to each subject-group-session_id table
% keyboard
subject_group_session_ids = 1:total_teaching_sessions;

% shuffle
subject_group_session_ids = subject_group_session_ids(randperm(length(subject_group_session_ids)));

% check that there is noug space in the time table 
available_time_slots = find(M7_rooms_timeSlots(:));
assert(length(available_time_slots)>=total_teaching_sessions,'#There is not enough classroom-hours availiable.')

%assign time slots to each subject-group-session_id
room_timeSlot_globalIDs_vs_group_globalIDs = zeros(size(M7_rooms_timeSlots));
% keyboard
room_timeSlot_globalID_vs_group_session_globalID(available_time_slots(1:length(subject_group_session_ids))) = subject_group_session_ids;

  % ---- Matrix 10: classroom group size ----


results.room_timeSlot_globalIDs_vs_group_globalIDs = room_timeSlot_globalIDs_vs_group_globalIDs; %  matrix. 
results.subject_vs_groups_vs_studentIDs = subject_groups;%cell array. enter subject and group id to get a vector of student ids
results.subject_vs_groups_globalIDs_range = subject_vs_groups_global_id;%matrix. sebject | group id range
results.group_globalIDs_vs_professorIDs = subjectGroup_professor_id;%matrix. enter group id to get a professor id
results.group_globalIDs_vs_group_size = group_globalIDs_vs_group_size;%matrix. enter group id to get group size

results.total_number_of_groups = total_number_of_groups; %scalar
results.group_globalIDs_vs_teaching_sessions_globalIDs_range = teaching_sessions_global_id;%matrix. group | teaching session id range
results.room_timeSlot_globalIDs_vs_group_session_globalIDs = room_timeSlot_globalID_vs_group_session_globalID;%vector. roomtimeSlot | group session id
end

