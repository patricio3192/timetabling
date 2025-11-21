function [duplicate_ids, missing_ids] = hard_contraints_check(data,results)

%% Extract problem parameters
studentIDs_vs_subjectIDs = data.studentIDs_vs_subjectIDs;%matrix. enter student id to get a vector of subject ids
%
subjectIDs_vs_number_of_weekly_sessions = data.subjectIDs_vs_number_of_weekly_sessions;%vector. enter subject id to get number of weekly sessions
%
professorsIDs_vs_subjectIDs = data.professorsIDs_vs_subjectIDs;%matrix. enter professor id to get a vector of possible subject ids
%
professorsIDs_vs_number_of_max_weekly_sessions = data.professorsIDs_vs_number_of_max_weekly_sessions;%vector. enter professor id to get number of max weekly sessions
%
roomIDs_vs_types = data.roomIDs_vs_types;%matrix. enter room id to get a vector of possible types
%
subjectIDs_vs_types = data.subjectIDs_vs_types;%vector. enter subject id to get type
%
roomIDs_vs_timeSlots = data.roomIDs_vs_timeSlots;%matrix. enter room id to get a vector of possible time slots
%
professorsIDs_vs_professor_timeSlots_availability = data.professorsIDs_vs_professor_timeSlots_availability;%matrix. enter professor id to get a vector of possible time slots (all weekly possible sessions)
%
roomIDs_vs_capacity = data.roomIDs_vs_capacity;%vector. enter room id to get capacity


%% Extract results
room_timeSlot_globalIDs_vs_group_globalIDs = results.room_timeSlot_globalIDs_vs_group_globalIDs; %  matrix. 
%
subject_vs_groups_vs_studentIDs = results.subject_vs_groups_vs_studentIDs;%cell array. enter subject and group id to get a vector of student ids
%
subject_vs_groups_globalIDs_range = results.subject_vs_groups_globalIDs_range;%matrix. subject | group id range
%
group_globalIDs_vs_professorIDs = results.group_globalIDs_vs_professorIDs;%matrix. enter group id to get a professor id
%
total_number_of_groups = results.total_number_of_groups; %scalar
%
group_globalIDs_vs_teaching_sessions_globalIDs_range = results.group_globalIDs_vs_teaching_sessions_globalIDs_range;%matrix. group | teaching session id range
%
room_timeSlot_globalIDs_vs_group_session_globalIDs = results.room_timeSlot_globalIDs_vs_group_session_globalIDs;%vector. roomtimeSlot | group session id
%
session_globalIDs_vs_group_globalIDs = zeros(total_number_of_teaching_sessions, 1);
for i = 1:length(group_globalIDs_vs_teaching_sessions_globalIDs_range)
    session_globalIDs_vs_group_globalIDs(group_globalIDs_vs_teaching_sessions_globalIDs_range(i,1):group_globalIDs_vs_teaching_sessions_globalIDs_range(i,2)) = i;
end
%
groups_globalIDs_vs_subjectIDs = zeros(total_number_of_groups, 1);
for i = 1:length(subject_vs_groups_globalIDs_range)
    groups_globalIDs_vs_subjectIDs(subject_vs_groups_globalIDs_range(i,1):subject_vs_groups_globalIDs_range(i,2)) = i;
end
%
% check bijectivity between room-time slots and session id
assert(length(unique(room_timeSlot_globalIDs_vs_group_session_globalIDs))==num_teaching_sessions,'bijectivity between room-time slots and session id failed');
teaching_sessions_globalIDs_vs_room_timeSlot_globalIDs(room_timeSlot_globalIDs_vs_group_session_globalIDs) = (1:num_room_time_slots);


end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% constraint functions

function check_room_assignments(room_timeSlot_globalIDs_vs_group_session_globalIDs,total_number_of_teaching_sessions)
% 1. check that all teaching sessions have been assigned to a room and time Slot
if ~(length(unique(room_timeSlot_globalIDs_vs_group_session_globalIDs(:)))==total_number_of_teaching_sessions)
warning('teaching sessions have been ommited in the time table');
%show teaching sassions that were not assigned a room-time-slot
missing_teaching_sessions = setdiff(1:total_number_of_teaching_sessions,unique(room_timeSlot_globalIDs_vs_group_session_globalIDs(:)));
end

%2. check that no two teaching sessions are assigned to the same room-time-slot. automatically satisfied
%%%%%

%3. Check that no teaching session is assigned outside of available room-time slots


%4. check that no teaching session is assigned to a room-time slot that was marked as not available. 
%FIXME? do we really need this?
if any(rooms_vs_timeSlots(find(room_timeSlot_globalIDs_vs_group_session_globalIDs(:)))==0)
warning('teaching session schedule outside availible time slots');
%show teaching sassions that were assigned to a room-time-slot that was marked as not available
wrongly_assigned_teaching_sessions = find(rooms_vs_timeSlots(find(room_timeSlot_globalIDs_vs_group_session_globalIDs(:)))==0);
end

end

function check_professor_assignments(professor_id,group_globalIDs_vs_professorIDs,group_globalIDs_vs_teaching_sessions_globalIDs_range,room_timeSlot_globalIDs_vs_group_session_globalIDs)

%find me the schedule of a professor
% find which groups the professor teaches
group_global_ids_for_professor_p = find(group_globalIDs_vs_professorIDs == professor_id);
% find the sessions for each group
teaching_sessionsglobal_ids_range_for_professor_p = group_globalIDs_vs_teaching_sessions_globalIDs_range(group_global_ids_for_professor_p, :);
% find current weekly load
weekly_load = sum(teaching_sessionsglobal_ids_range_for_professor_p(:,2) - teaching_sessionsglobal_ids_range_for_professor_p(:,1) + 1);
% generate teaching sessions global ids
for i = 1:weekly_load
    teaching_sessionsglobal_ids_for_professor_p = [teaching_sessionsglobal_ids_for_professor_p;teaching_sessionsglobal_ids_range_for_professor_p(i,1):teaching_sessionsglobal_ids_range_for_professor_p(i,2)];
end
% find room time slots for each teaching session
room_timeSlot_globalIDs_for_professor_p = room_timeSlot_globalIDs_vs_group_session_globalIDs(teaching_sessionsglobal_ids_for_professor_p);

%now we should have enough information to check the hard constraints for the professor
%1. check for weekly load
if weekly_load > professorsIDs_vs_number_of_max_weekly_sessions(professor_id)
    warning('#weekly load for professor %d exceeds maximum allowed', professor_id);
    %show by how much
    weekly_load_excess = weekly_load - professorsIDs_vs_number_of_max_weekly_sessions(professor_id);   
end

%2. check for professor's mass conservation
%convert room_timeSlot_globalIDs_for_professor_p to room vs time slot and make sure that
% the professor does not need to clone
[row_room_time_mat, col_room_time_mat] = ind2sub(size(roomIDs_vs_timeSlots), room_timeSlot_globalIDs_for_professor_p);
if length(unique(col_room_time_mat))<length(col_room_time_mat)
    warning('#professor %d needs to clone', professor_id);
    %show problematic time slots
    problematic_time_slots = setdiff(col_room_time_mat,unique(col_room_time_mat));
    %find me the sessions global IDs for the problematic time slots
    [~, idx] = ismember(col_room_time_mat,problematic_time_slots);
    %show me the sessions global IDs for the problematic time slots
    problematic_sessions_global_ids = room_timeSlot_globalIDs_vs_group_session_globalIDs(idx);
    %show me the groups for the problematic sessions
    problematic_group_ids = find(group_globalIDs_vs_teaching_sessions_globalIDs_range(:,1)<=problematic_sessions_global_ids & group_globalIDs_vs_teaching_sessions_globalIDs_range(:,2)>=problematic_sessions_global_ids);
    %show me the subjects for the problematic groups
    problematic_subject_ids = find(subject_vs_groups_globalIDs_range(:,1)<=problematic_group_ids & subject_vs_groups_globalIDs_range(:,2)>=problematic_group_ids);
end

%3. check for professor's availability
if any(professorsIDs_vs_professor_timeSlots_availability(professor_id, col_room_time_mat)==0)
    warning('#professor %d is not available for the assigned time slots', professor_id);
    %show me the time slots that were wrongly assigned
    problematic_time_slots_or_professor_p_availability_schedule = find(professorsIDs_vs_professor_timeSlots_availability(professor_id, col_room_time_mat)==0);
end


% 4. Subject Competency & Professors can only teach assigned subjects (MISSING) \\


end

function check_room_type_compatibility(num_teaching_sessions,session_globalIDs_vs_group_globalIDs,groups_globalIDs_vs_subjectIDs,subjectIDs_vs_types,teaching_sessions_globalIDs_vs_room_timeSlot_globalIDs,roomIDs_vs_types)

sessions_info = zeros(num_teaching_sessions,5);
sessions_info(:,1) = (1:num_teaching_sessions)';
sessions_info(:,2) = session_globalIDs_vs_group_globalIDs;
sessions_info(:,3) = groups_globalIDs_vs_subjectIDs(session_globalIDs_vs_group_globalIDs);
sessions_info(:,4) = subjectIDs_vs_types(sessions_info(:,3)); % we have here the required type of room for the session.
sessions_info(:,5) = teaching_sessions_globalIDs_vs_room_timeSlot_globalIDs; %we have here the space-time slot.
[booked_room,time] = ind2sub(size(roomIDs_vs_timeSlots),sessions_info(:,5));
%check for each session.
session_info(:,6) = booked_room;
session_info(:,7) = roomIDs_vs_types(booked_room);
session_info(:,8) = roomIDs_vs_capacity(booked_room);
%compare the two:

incorrect_rooms = find(session_info(:,4) ~= session_info(:,7));
if ~isempty(incorrect_rooms)
warning('#room type compatibility check failed for %d sessions', length(incorrect_rooms));
end

global_sessionsIDs_with_too_small_rooms = find(session_info(:,8)<group_globalIDs_vs_group_size(session_globalIDs_vs_group_globalIDs));
if ~isempty(global_sessionsIDs_with_too_small_rooms)
warning('#room capacity compatibility check failed for %d sessions', length(global_sessionsIDs_with_too_small_rooms));
end

end

function check_student_schedule_compatibility()

end
function check_subject_weekly_sessions_requirement()
end
