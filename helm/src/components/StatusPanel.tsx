import React, { useEffect, useRef } from 'react';
import { LogEntry } from '../types';

interface StatusPanelProps {
  logs: LogEntry[];
  currentTask: string;
  isRunning: boolean;
}

export const StatusPanel: React.FC<StatusPanelProps> = ({ logs, currentTask, isRunning }) => {
  const logsEndRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    logsEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [logs]);

  const typeColors: Record<string, string> = {
    info: '#888',
    action: '#00d4ff',
    report: '#c084fc',
    decision: '#ffd700',
    approval: '#00ff9d',
  };

  const formatTime = (date: Date) => {
    return date.toLocaleTimeString('en-US', { hour12: false });
  };

  return (
    <div className="status-panel">
      <div className="status-header">
        <span className="status-title">MISSION LOG</span>
        {isRunning && <span className="status-running">● ACTIVE</span>}
      </div>

      {currentTask && (
        <div className="current-mission">
          <span className="mission-label">OBJECTIVE:</span>
          <span className="mission-text">{currentTask}</span>
        </div>
      )}

      <div className="logs-container">
        {logs.map((log) => (
          <div key={log.id} className="log-entry" style={{ borderLeftColor: typeColors[log.type] }}>
            <span className="log-time">{formatTime(log.timestamp)}</span>
            <span className="log-agent" style={{ color: typeColors[log.type] }}>
              [{log.agentName}]
            </span>
            <span className="log-message">{log.message}</span>
          </div>
        ))}
        <div ref={logsEndRef} />
      </div>
    </div>
  );
};
