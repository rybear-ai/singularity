import React from 'react';
import { WorkflowCanvas, TaskInput, StatusPanel, ApprovalModal } from './components';
import { useWorkflowSimulation } from './hooks/useWorkflowSimulation';
import './App.css';

const App: React.FC = () => {
  const {
    agents,
    connections,
    logs,
    isRunning,
    currentTask,
    awaitingApproval,
    taskComplete,
    startSimulation,
    handleApproval,
    reset,
  } = useWorkflowSimulation();

  return (
    <div className="helm-app">
      {/* Header */}
      <header className="helm-header">
        <div className="helm-logo">
          <span className="logo-icon">⬡</span>
          <span className="logo-text">HELM</span>
          <span className="logo-subtitle">Agent Workflow Simulator</span>
        </div>
        <div className="helm-status">
          {isRunning && <span className="status-badge running">EXECUTING</span>}
          {awaitingApproval && <span className="status-badge approval">AWAITING APPROVAL</span>}
          {taskComplete && <span className="status-badge complete">MISSION COMPLETE</span>}
          {!isRunning && !awaitingApproval && !taskComplete && (
            <span className="status-badge idle">STANDING BY</span>
          )}
        </div>
        {(taskComplete || awaitingApproval) && (
          <button className="reset-btn" onClick={reset}>
            NEW MISSION
          </button>
        )}
      </header>

      {/* Main Content */}
      <main className="helm-main">
        {/* Workflow Canvas */}
        <div className="canvas-section">
          <WorkflowCanvas agents={agents} connections={connections} />
        </div>

        {/* Side Panel */}
        <aside className="side-panel">
          <StatusPanel logs={logs} currentTask={currentTask} isRunning={isRunning} />
        </aside>
      </main>

      {/* Task Input Footer */}
      <footer className="helm-footer">
        <TaskInput onSubmit={startSimulation} disabled={isRunning || awaitingApproval} />
      </footer>

      {/* Approval Modal */}
      <ApprovalModal
        visible={awaitingApproval}
        taskDescription={currentTask}
        onApprove={() => handleApproval(true)}
        onReject={() => handleApproval(false)}
      />
    </div>
  );
};

export default App;
