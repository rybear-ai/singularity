import React from 'react';

interface ApprovalModalProps {
  visible: boolean;
  taskDescription: string;
  onApprove: () => void;
  onReject: () => void;
}

export const ApprovalModal: React.FC<ApprovalModalProps> = ({
  visible,
  taskDescription,
  onApprove,
  onReject,
}) => {
  if (!visible) return null;

  return (
    <div className="approval-overlay">
      <div className="approval-modal">
        <div className="approval-header">
          <span className="approval-icon">◆</span>
          <span className="approval-title">APEX AWAITING AUTHORIZATION</span>
        </div>

        <div className="approval-content">
          <p className="approval-message">
            All agents have completed analysis. APEX recommends proceeding with mission execution.
          </p>
          <div className="approval-task">
            <span className="task-label">MISSION:</span>
            <span className="task-text">{taskDescription}</span>
          </div>
        </div>

        <div className="approval-actions">
          <button className="approval-btn reject" onClick={onReject}>
            REJECT
          </button>
          <button className="approval-btn approve" onClick={onApprove}>
            AUTHORIZE
          </button>
        </div>
      </div>
    </div>
  );
};
