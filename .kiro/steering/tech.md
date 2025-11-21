# Technology Stack

## Primary Language
- **MATLAB/Octave** - All code is written for compatibility with both MATLAB and GNU Octave

## Build System & Commands
- No formal build system required
- Run scripts directly in MATLAB/Octave environment
- Main entry point: `t1_sintetic_table_generation.m`

### Common Commands
```matlab
% Run main synthetic data generation
run('t1_sintetic_table_generation.m')

% Add utilities to path (done automatically in main script)
addpath('./Utils')

% Set random seed for reproducible results
rand("seed", 42)
```

## Dependencies
- No external libraries required
- Uses built-in MATLAB/Octave functions only
- Compatible with both proprietary MATLAB and open-source Octave

## Data Structures
- Primarily uses matrices and cell arrays for data representation
- Struct-based data bundling for complex objects
- Matrix naming convention: `M1_`, `M2_`, etc. for different constraint matrices

## Key Libraries/Functions Used
- `randi()` - Random integer generation
- `randperm()` - Random permutations
- `assert()` - Input validation
- `find()` - Matrix element location
- `sum()` - Matrix operations
- `figure()` - Plotting (for visualization utilities)