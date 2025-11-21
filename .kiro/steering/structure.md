# Project Structure

## Directory Organization

```
├── Utils/                          # Utility functions and algorithms
│   ├── generate_random_timetable.m  # Core data generation function
│   ├── check_data_validity.m       # Data validation and consistency checks
│   ├── naive_timetable_guess.m     # Basic scheduling algorithm
│   ├── graph_visualization.m       # Visualization utilities
│   └── random_timetablev1.m        # Alternative data generation approach
├── t1_sintetic_table_generation.m  # Main entry point script
└── octave-workspace               # Octave session data (auto-generated)
```

## File Naming Conventions
- Main scripts: descriptive names with underscores (e.g., `t1_sintetic_table_generation.m`)
- Utility functions: verb_noun pattern (e.g., `generate_random_timetable.m`, `check_data_validity.m`)
- Matrix variables: `M{number}_{description}` pattern (e.g., `M1_student_subjects`)

## Code Organization Patterns
- **Main Script**: Entry point that sets parameters, calls utilities, and orchestrates the workflow
- **Utils Directory**: Contains all reusable functions, each in its own file
- **Data Flow**: Main script → Utils functions → Results validation
- **Path Management**: Main script adds `./Utils` to path for function access

## Function Structure
- Input validation using `assert()` statements
- Clear parameter documentation in function headers
- Struct-based return values for complex data
- Consistent matrix naming within functions

## Data Representation
- **Input Data**: Struct with named fields for different constraint matrices
- **Results**: Struct containing solution components (groups, assignments, timetables)
- **Matrices**: Binary matrices for relationships, integer vectors for quantities