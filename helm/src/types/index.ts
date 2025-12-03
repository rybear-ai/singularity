export type AgentRole = 'specialist' | 'manager' | 'executive';
export type AgentStatus = 'idle' | 'working' | 'reporting' | 'complete' | 'waiting';

export interface Agent {
  id: string;
  name: string;
  role: AgentRole;
  icon: string;
  specialty: string;
  color: string;
  x: number;
  y: number;
  status: AgentStatus;
  progress: number;
  currentTask?: string;
  reportsTo?: string;
}

export interface TaskStep {
  id: string;
  agentId: string;
  action: string;
  duration: number;
  targetAgentId?: string;
}

export interface WorkflowTask {
  id: string;
  description: string;
  steps: TaskStep[];
  currentStep: number;
  status: 'pending' | 'running' | 'awaiting_approval' | 'approved' | 'rejected';
}

export interface Connection {
  fromId: string;
  toId: string;
  active: boolean;
  progress: number;
}

export interface LogEntry {
  id: string;
  timestamp: Date;
  agentId: string;
  agentName: string;
  message: string;
  type: 'info' | 'action' | 'report' | 'decision' | 'approval';
}
