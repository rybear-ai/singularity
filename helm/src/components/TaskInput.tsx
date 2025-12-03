import React, { useState } from 'react';

interface TaskInputProps {
  onSubmit: (task: string) => void;
  disabled: boolean;
}

export const TaskInput: React.FC<TaskInputProps> = ({ onSubmit, disabled }) => {
  const [task, setTask] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (task.trim() && !disabled) {
      onSubmit(task.trim());
      setTask('');
    }
  };

  const presets = [
    'Analyze codebase and find security vulnerabilities',
    'Research market data and generate report',
    'Build and deploy new feature module',
    'Process dataset and extract insights',
  ];

  return (
    <div className="task-input-container">
      <form onSubmit={handleSubmit} className="task-form">
        <input
          type="text"
          value={task}
          onChange={(e) => setTask(e.target.value)}
          placeholder="Enter mission objective..."
          className="task-input"
          disabled={disabled}
        />
        <button type="submit" className="task-submit" disabled={disabled || !task.trim()}>
          DEPLOY
        </button>
      </form>
      <div className="task-presets">
        {presets.map((preset, i) => (
          <button
            key={i}
            className="preset-btn"
            onClick={() => !disabled && onSubmit(preset)}
            disabled={disabled}
          >
            {preset.length > 40 ? preset.slice(0, 40) + '...' : preset}
          </button>
        ))}
      </div>
    </div>
  );
};
