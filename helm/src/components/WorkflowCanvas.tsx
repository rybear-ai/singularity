import React from 'react';
import { Agent, Connection } from '../types';
import { AgentNode } from './AgentNode';
import { ConnectionLine } from './ConnectionLine';

interface WorkflowCanvasProps {
  agents: Agent[];
  connections: Connection[];
}

export const WorkflowCanvas: React.FC<WorkflowCanvasProps> = ({ agents, connections }) => {
  // Pre-defined structural connections (hierarchy lines)
  const hierarchyLines = [
    // Managers to Executive
    { from: 'mgr-ops', to: 'exec-1' },
    { from: 'mgr-intel', to: 'exec-1' },
    // Specialists to Managers
    { from: 'spec-code', to: 'mgr-ops' },
    { from: 'spec-data', to: 'mgr-ops' },
    { from: 'spec-research', to: 'mgr-intel' },
    { from: 'spec-verify', to: 'mgr-intel' },
  ];

  return (
    <div className="workflow-canvas">
      {/* Background grid */}
      <div className="canvas-grid" />

      {/* Hierarchy lines (always visible, dimmed) */}
      <svg className="hierarchy-svg">
        {hierarchyLines.map((line) => {
          const fromAgent = agents.find(a => a.id === line.from);
          const toAgent = agents.find(a => a.id === line.to);
          if (!fromAgent || !toAgent) return null;

          return (
            <line
              key={`${line.from}-${line.to}`}
              x1={`${fromAgent.x}%`}
              y1={`${fromAgent.y + 2}%`}
              x2={`${toAgent.x}%`}
              y2={`${toAgent.y + 8}%`}
              stroke="#1a1a2e"
              strokeWidth="1"
              strokeDasharray="4,4"
            />
          );
        })}
      </svg>

      {/* Active connections */}
      {connections.map((conn) => (
        <ConnectionLine
          key={`${conn.fromId}-${conn.toId}`}
          connection={conn}
          agents={agents}
        />
      ))}

      {/* Agent nodes */}
      {agents.map((agent) => (
        <AgentNode key={agent.id} agent={agent} />
      ))}

      {/* Level labels */}
      <div className="level-label executive">EXECUTIVE</div>
      <div className="level-label manager">MANAGERS</div>
      <div className="level-label specialist">SPECIALISTS</div>
    </div>
  );
};
