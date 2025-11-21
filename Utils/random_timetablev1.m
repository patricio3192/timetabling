function data = generate_random_timetable(N_E, N_M, N_P, N_A, N_T, N_types, subjects_per_student, subject_hours_per_week, subjects_per_professor, professor_work_load)
    % Generates random but plausible timetable data
    % OUTPUT: data struct with fields
    %   .StudentGroups  [#rows x 3]   (student_id, subject_id, group_id)
    %   .ProfGroups     [#rows x 3]   (subject_id, group_id, professor_id)
    %   .Schedule       [#rows x 5]   (subject_id, group_id, session_id, classroom_id, time_slot)
    %   .SubjectHours   [N_M x 1]     required weekly hours for each subject
    %   .ClassroomTypes [N_A x 1]     type for each classroom
    %   .SubjectTypes   [N_M x 1]     required type for each subject
  
    % -----------------------------
    % Step 1: Assign weekly hours to each subject
    % -----------------------------
    SubjectHours = randi(subject_hours_per_week, N_M, 1);
  
    % -----------------------------
    % Step 2: Assign subject requirements for classroom type
    % -----------------------------
    SubjectTypes = randi(N_types, N_M, 1);
  
    % -----------------------------
    % Step 3: Assign classroom types
    % -----------------------------
    ClassroomTypes = randi(N_types, N_A, 1);
  
    % -----------------------------
    % Step 4: Assign students to subjects (StudentGroups)
    % -----------------------------
    StudentGroups = [];
    max_groups_per_subject = 3; % assumption: at most 3 groups per subject
  
    for e = 1:N_E
      % number of subjects this student takes
      num_subj = randi(subjects_per_student);
      subj_list = randperm(N_M, num_subj);
      for s = subj_list
        % pick a random group for this subject
        g = randi(max_groups_per_subject);
        StudentGroups = [StudentGroups; e, s, g];
      end
    end
  
    % -----------------------------
    % Step 5: Assign professors to subjects & groups (ProfGroups)
    % -----------------------------
    ProfGroups = [];
    for s = 1:N_M
      % number of groups that subject actually has
      groups_for_s = unique(StudentGroups(StudentGroups(:,2)==s, 3));
      for g = groups_for_s'
        p = randi(N_P); % random professor
        ProfGroups = [ProfGroups; s, g, p];
      end
    end
  
    % -----------------------------
    % Step 6: Schedule sessions (Schedule)
    % -----------------------------
    Schedule = [];
    for s = 1:N_M
      groups_for_s = unique(StudentGroups(StudentGroups(:,2)==s, 3));
      for g = groups_for_s'
        hours = SubjectHours(s);
        for h = 1:hours
          classroom = randi(N_A);
          time_slot = randi(N_T);
          Schedule = [Schedule; s, g, h, classroom, time_slot];
        end
      end
    end
  
    % -----------------------------
    % Wrap into struct
    % -----------------------------
    data.StudentGroups = StudentGroups;
    data.ProfGroups = ProfGroups;
    data.Schedule = Schedule;
    data.SubjectHours = SubjectHours;
    data.ClassroomTypes = ClassroomTypes;
    data.SubjectTypes = SubjectTypes;
  end
  