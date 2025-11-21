function data = generate_random_timetable(N_E, N_M, N_P, N_A, N_T, N_types,subjects_per_student, subject_hours_per_week,...
  subjects_per_professor,professor_work_load,classroom_capacity_range)
  % N_E = number of students
  % N_M = number of subjects
  % N_P = number of professors
  % N_A = number of rooms
  % N_T = number of time slots (week days*hours/day)
  % N_types = number of classroom/subject types

  assert(N_M> subjects_per_student(2),'# error');
  assert(N_M> subjects_per_professor(2),'# error');

  % ---- Matrix 1: Students vs Subjects ----
  studentIDs_vs_subjectIDs = zeros(N_E, N_M);
  for e = 1:N_E
    k = randi([subjects_per_student(1), subjects_per_student(2)]); % number of subjects per student
    subs = randperm(N_M, k);
    studentIDs_vs_subjectIDs(e, subs) = 1;

  end

  % ---- Matrix 2: Subject vs Hours ----
  subjectIDs_vs_number_of_weekly_sessions = randi(subject_hours_per_week, N_M, 1);

  % ---- Matrix 3: Professors vs Subjects ----
  professorsIDs_vs_subjectIDs = zeros(N_P, N_M);
  for p = 1:N_P
    k = randi([subjects_per_professor(1), subjects_per_professor(2)]);
    subs = randperm(N_M, k);
    professorsIDs_vs_subjectIDs(p, subs) = 1;
  end

  % ---- Matrix 4: Professor vs work load ----
  professorsIDs_vs_number_of_max_weekly_sessions = randi(professor_work_load, N_P, 1);

  % ---- Matrix 5: rooms vs Types ----
  roomIDs_vs_types = zeros(N_A, N_types);
  for a = 1:N_A
    typ = randi(N_types);
    roomIDs_vs_types(a, typ) = 1;
  end

  % ---- Matrix 6: Subjects vs Types ----
  subjectIDs_vs_types = zeros(N_M, N_types);
  for m = 1:N_M
    typ = randi(N_types);
    subjectIDs_vs_types(m, typ) = 1;
  end

  % ---- Matrix 7: rooms vs Hours ----
  % availability (1=available, 0=not available)
  density = 0.8; % 80% of slots are available
  roomIDs_vs_timeSlots = rand(N_A, N_T) < density;

  % ---- Matrix 8: professor availability ----
  professorsIDs_vs_professor_timeSlots_availability = rand(N_P, N_T) < density;

  % ---- Matrix 9: classroom capacity ----
  roomIDs_vs_capacity = randi(classroom_capacity_range, N_A, 1);

  

  % ---- Bundle results ----
  data.studentIDs_vs_subjectIDs = studentIDs_vs_subjectIDs;
  data.subjectIDs_vs_number_of_weekly_sessions = subjectIDs_vs_number_of_weekly_sessions;
  data.professorsIDs_vs_subjectIDs = professorsIDs_vs_subjectIDs;
  data.professorsIDs_vs_number_of_max_weekly_sessions = professorsIDs_vs_number_of_max_weekly_sessions;
  data.roomIDs_vs_types = roomIDs_vs_types;
  data.subjectIDs_vs_types = subjectIDs_vs_types;
  data.roomIDs_vs_timeSlots = roomIDs_vs_timeSlots;
  data.professorsIDs_vs_professor_timeSlots_availability = professorsIDs_vs_professor_timeSlots_availability;
  data.roomIDs_vs_capacity = roomIDs_vs_capacity;
  data.total_number_of_teaching_sessions = sum(subjectIDs_vs_number_of_weekly_sessions);
end
