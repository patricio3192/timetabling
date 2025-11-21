function valid = check_data_validity(data)
    M1_student_subjects = data.student_subjects;
    M2_subject_weekly_sessions = data.subject_hours;
    M3_professors_subjects = data.professors_subjects;
    M4_professors_workload = data.professors_hours;
    M5_rooms_types = data.rooms_types;
    M6_Subjects_types = data.subjects_types;
    M7_rooms_timeSlots = data.rooms_timeSlots;
    valid  = true;
    % Number of students per subject
    students_per_subject = sum(M1_student_subjects,1);
    
    % Check 1: each subject has a professor
    covered = sum(M3_professors_subjects,1) > 0;
    if any(~covered)
        valid = false;
      fprintf("Invalid: some subjects have no professor.\n");
    end
    
    % Check 2: professor workloads vs subjects
    for p = 1:size(M3_professors_subjects,1)
      hours_avail = sum(M2_subject_weekly_sessions .* M3_professors_subjects(p,:)');
    %   keyboard
      if hours_avail < M4_professors_workload(p)
        valid = false'
        fprintf("Warning: professor %d workload (%d) exceeds subjects they can teach (%d)\n", ...
                p, M4_professors_workload(p), hours_avail);
      end
    end
    
    % Check 3: enough classroom hours total asssuming a single group.
    total_subject_hours = sum(M2_subject_weekly_sessions);
    total_classroom_hours = sum(M7_rooms_timeSlots(:));
    if total_classroom_hours < total_subject_hours
        valid = false;
      fprintf("Invalid: not enough classroom slots.\n");
    end
  end
  