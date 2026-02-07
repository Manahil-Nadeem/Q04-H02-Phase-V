import React, { useState } from 'react';

const TodoItem = ({ todo, onUpdate, onDelete }) => {
  const [isEditing, setIsEditing] = useState(false);
  const [editData, setEditData] = useState({
    title: todo.title,
    description: todo.description,
    completed: todo.completed
  });

  const handleEditChange = (e) => {
    const { name, value, type, checked } = e.target;
    setEditData(prev => ({
      ...prev,
      [name]: type === 'checkbox' ? checked : value
    }));
  };

  const handleSaveEdit = () => {
    onUpdate(todo.id, editData);
    setIsEditing(false);
  };

  const handleToggleComplete = () => {
    onUpdate(todo.id, { ...todo, completed: !todo.completed });
  };

  return (
    <li className="todo-item">
      {isEditing ? (
        <div className="edit-form">
          <div className="form-group">
            <input
              type="text"
              name="title"
              value={editData.title}
              onChange={handleEditChange}
              className="edit-input"
            />
          </div>
          <div className="form-group">
            <textarea
              name="description"
              value={editData.description}
              onChange={handleEditChange}
              className="edit-input"
            />
          </div>
          <div className="form-group">
            <label>
              <input
                type="checkbox"
                name="completed"
                checked={editData.completed}
                onChange={handleEditChange}
              />
              Completed
            </label>
          </div>
          <div className="todo-actions">
            <button className="action-btn edit-btn" onClick={handleSaveEdit}>
              Save
            </button>
            <button 
              className="action-btn delete-btn" 
              onClick={() => setIsEditing(false)}
            >
              Cancel
            </button>
          </div>
        </div>
      ) : (
        <>
          <div className="todo-info">
            <div className={`todo-title ${todo.completed ? 'completed-task' : ''}`}>
              {todo.title}
            </div>
            {todo.description && (
              <div className="todo-description">{todo.description}</div>
            )}
            <div className={todo.completed ? 'todo-completed' : 'todo-not-completed'}>
              {todo.completed ? 'Completed' : 'Not completed'}
            </div>
          </div>
          <div className="todo-actions">
            <button 
              className="action-btn toggle-complete-btn" 
              onClick={handleToggleComplete}
            >
              {todo.completed ? 'Undo' : 'Complete'}
            </button>
            <button 
              className="action-btn edit-btn" 
              onClick={() => setIsEditing(true)}
            >
              Edit
            </button>
            <button 
              className="action-btn delete-btn" 
              onClick={() => onDelete(todo.id)}
            >
              Delete
            </button>
          </div>
        </>
      )}
    </li>
  );
};

export default TodoItem;