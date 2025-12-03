import React from 'react';
import { Agent, Connection } from '../types';

interface ConnectionLineProps {
  connection: Connection;
  agents: Agent[];
}

export const ConnectionLine: React.FC<ConnectionLineProps> = ({ connection, agents }) => {
  const fromAgent = agents.find(a => a.id === connection.fromId);
  const toAgent = agents.find(a => a.id === connection.toId);

  if (!fromAgent || !toAgent || !connection.active) return null;

  // Calculate positions (adjust for node center)
  const x1 = fromAgent.x;
  const y1 = fromAgent.y + 5;
  const x2 = toAgent.x;
  const y2 = toAgent.y + 5;

  return (
    <svg className="connection-svg">
      <defs>
        <linearGradient id={`grad-${connection.fromId}-${connection.toId}`} x1="0%" y1="0%" x2="100%" y2="0%">
          <stop offset="0%" stopColor={fromAgent.color} />
          <stop offset="100%" stopColor={toAgent.color} />
        </linearGradient>
      </defs>
      <line
        x1={`${x1}%`}
        y1={`${y1}%`}
        x2={`${x2}%`}
        y2={`${y2}%`}
        stroke={`url(#grad-${connection.fromId}-${connection.toId})`}
        strokeWidth="2"
        className="connection-line active"
      />
      {/* Animated particle */}
      <circle r="4" fill={fromAgent.color} className="data-particle">
        <animateMotion
          dur="1s"
          repeatCount="indefinite"
          path={`M${x1 * 10},${y1 * 6} L${x2 * 10},${y2 * 6}`}
        />
      </circle>
    </svg>
  );
};
