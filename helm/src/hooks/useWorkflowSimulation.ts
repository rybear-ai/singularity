import { useState, useCallback, useRef } from 'react';
import { Agent, Connection, LogEntry, AgentStatus } from '../types';
import { createAgents, generateWorkflowSteps } from '../data/agents';

interface SimulationState {
  agents: Agent[];
  connections: Connection[];
  logs: LogEntry[];
  isRunning: boolean;
  currentTask: string;
  awaitingApproval: boolean;
  taskComplete: boolean;
}

export const useWorkflowSimulation = () => {
  const [state, setState] = useState<SimulationState>({
    agents: createAgents(),
    connections: [],
    logs: [],
    isRunning: false,
    currentTask: '',
    awaitingApproval: false,
    taskComplete: false,
  });

  const simulationRef = useRef<NodeJS.Timeout | null>(null);

  const addLog = useCallback((agentId: string, agentName: string, message: string, type: LogEntry['type']) => {
    const entry: LogEntry = {
      id: `log-${Date.now()}-${Math.random()}`,
      timestamp: new Date(),
      agentId,
      agentName,
      message,
      type,
    };
    setState(prev => ({
      ...prev,
      logs: [...prev.logs.slice(-50), entry], // Keep last 50 logs
    }));
  }, []);

  const updateAgentStatus = useCallback((agentId: string, status: AgentStatus, task?: string, progress?: number) => {
    setState(prev => ({
      ...prev,
      agents: prev.agents.map(a =>
        a.id === agentId
          ? { ...a, status, currentTask: task, progress: progress ?? a.progress }
          : a
      ),
    }));
  }, []);

  const setConnection = useCallback((fromId: string, toId: string, active: boolean) => {
    setState(prev => {
      const existingIdx = prev.connections.findIndex(c => c.fromId === fromId && c.toId === toId);
      if (existingIdx >= 0) {
        const newConnections = [...prev.connections];
        newConnections[existingIdx] = { ...newConnections[existingIdx], active };
        return { ...prev, connections: newConnections };
      }
      return {
        ...prev,
        connections: [...prev.connections, { fromId, toId, active, progress: 0 }],
      };
    });
  }, []);

  const runStep = useCallback(async (
    step: { agentId: string; action: string; duration: number; targetAgentId?: string },
    agents: Agent[]
  ) => {
    const agent = agents.find(a => a.id === step.agentId);
    if (!agent) return;

    // Set agent to working
    updateAgentStatus(step.agentId, 'working', step.action, 0);
    addLog(step.agentId, agent.name, step.action, step.targetAgentId ? 'report' : 'action');

    // If reporting to another agent, show connection
    if (step.targetAgentId) {
      setConnection(step.agentId, step.targetAgentId, true);
      updateAgentStatus(step.agentId, 'reporting', step.action, 0);
    }

    // Simulate progress
    const progressInterval = 50;
    const progressSteps = step.duration / progressInterval;
    let currentProgress = 0;

    await new Promise<void>(resolve => {
      const interval = setInterval(() => {
        currentProgress += 100 / progressSteps;
        updateAgentStatus(step.agentId, step.targetAgentId ? 'reporting' : 'working', step.action, Math.min(currentProgress, 100));
        if (currentProgress >= 100) {
          clearInterval(interval);
          resolve();
        }
      }, progressInterval);
    });

    // Clean up
    if (step.targetAgentId) {
      setConnection(step.agentId, step.targetAgentId, false);
    }
    updateAgentStatus(step.agentId, 'complete', undefined, 100);
  }, [updateAgentStatus, addLog, setConnection]);

  const startSimulation = useCallback(async (taskDescription: string) => {
    // Reset state
    setState(prev => ({
      ...prev,
      agents: createAgents(),
      connections: [],
      logs: [],
      isRunning: true,
      currentTask: taskDescription,
      awaitingApproval: false,
      taskComplete: false,
    }));

    addLog('system', 'HELM', `Mission initiated: "${taskDescription}"`, 'info');

    const steps = generateWorkflowSteps(taskDescription);
    const agents = createAgents();

    // Execute steps sequentially
    for (const step of steps) {
      await runStep(step, agents);
      await new Promise(resolve => setTimeout(resolve, 300)); // Brief pause between steps
    }

    // Request approval
    setState(prev => ({
      ...prev,
      isRunning: false,
      awaitingApproval: true,
    }));
    addLog('exec-1', 'APEX', 'Awaiting operator approval for final execution', 'approval');
  }, [addLog, runStep]);

  const handleApproval = useCallback((approved: boolean) => {
    if (approved) {
      addLog('system', 'HELM', 'Mission APPROVED - Executing final protocols', 'decision');
      setState(prev => ({
        ...prev,
        awaitingApproval: false,
        taskComplete: true,
        agents: prev.agents.map(a => ({ ...a, status: 'idle', progress: 0, currentTask: undefined })),
      }));
    } else {
      addLog('system', 'HELM', 'Mission REJECTED - Standing down', 'decision');
      setState(prev => ({
        ...prev,
        awaitingApproval: false,
        taskComplete: false,
        agents: prev.agents.map(a => ({ ...a, status: 'idle', progress: 0, currentTask: undefined })),
        connections: [],
      }));
    }
  }, [addLog]);

  const reset = useCallback(() => {
    if (simulationRef.current) {
      clearTimeout(simulationRef.current);
    }
    setState({
      agents: createAgents(),
      connections: [],
      logs: [],
      isRunning: false,
      currentTask: '',
      awaitingApproval: false,
      taskComplete: false,
    });
  }, []);

  return {
    ...state,
    startSimulation,
    handleApproval,
    reset,
  };
};
