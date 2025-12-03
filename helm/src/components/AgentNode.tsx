import React from 'react';
import { Agent } from '../types';

interface AgentNodeProps {
  agent: Agent;
}

export const AgentNode: React.FC<AgentNodeProps> = ({ agent }) => {
  const statusColors: Record<string, string> = {
    idle: '#333',
    working: agent.color,
    reporting: '#00d4ff',
    complete: '#00ff9d',
    waiting: '#ffd700',
  };

  const pulseClass = agent.status === 'working' || agent.status === 'reporting' ? 'pulse' : '';

  return (
    <div
      className={`agent-node ${pulseClass}`}
      style={{
        left: `${agent.x}%`,
        top: `${agent.y}%`,
        borderColor: statusColors[agent.status] || agent.color,
        boxShadow: agent.status !== 'idle' ? `0 0 20px ${statusColors[agent.status]}40` : 'none',
      }}
    >
      <div className="agent-icon" style={{ color: agent.color }}>
        {agent.icon}
      </div>
      <div className="agent-name">{agent.name}</div>
      <div className="agent-role">{agent.specialty}</div>

      {agent.status !== 'idle' && (
        <div className="agent-progress-bar">
          <div
            className="agent-progress-fill"
            style={{
              width: `${agent.progress}%`,
              backgroundColor: agent.color,
            }}
          />
        </div>
      )}

      {agent.currentTask && (
        <div className="agent-task">{agent.currentTask}</div>
      )}

      <div
        className="agent-status-indicator"
        style={{ backgroundColor: statusColors[agent.status] }}
      />
    </div>
  );
};
