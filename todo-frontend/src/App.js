import React, { useState, useEffect } from 'react';

function App() {
  const [todos, setTodos] = useState([]);
  const [inputValue, setInputValue] = useState('');
  const [chatMessages, setChatMessages] = useState([
    { id: 1, text: 'Hello! I am your Todo Chatbot. Type a todo to add it.', sender: 'bot' }
  ]);

  const BACKEND_URL = process.env.REACT_APP_BACKEND_URL || 'http://localhost:5000';

  useEffect(() => {
    fetchTodos();
  }, []);

  const fetchTodos = async () => {
    try {
      const response = await fetch(\\/api/todos\);
      const data = await response.json();
      setTodos(data);
    } catch (error) {
      console.error('Error fetching todos:', error);
    }
  };

  const addTodo = async (text) => {
    try {
      const response = await fetch(\\/api/todos\, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ title: text, completed: false }),
      });
      
      const newTodo = await response.json();
      setTodos([...todos, newTodo]);
      
      // Add bot response
      setChatMessages(prev => [
        ...prev,
        { id: prev.length + 1, text: \Added: "\" to your todo list.\, sender: 'bot' }
      ]);
    } catch (error) {
      console.error('Error adding todo:', error);
    }
  };

  const deleteTodo = async (id) => {
    try {
      await fetch(\\/api/todos/\\, {
        method: 'DELETE',
      });
      
      setTodos(todos.filter(todo => todo.id !== id));
    } catch (error) {
      console.error('Error deleting todo:', error);
    }
  };

  const handleSendMessage = () => {
    if (inputValue.trim() === '') return;
    
    // Add user message
    const userMessage = { id: chatMessages.length + 1, text: inputValue, sender: 'user' };
    setChatMessages(prev => [...prev, userMessage]);
    
    // Process command
    if (inputValue.toLowerCase().startsWith('add ')) {
      const todoText = inputValue.substring(4); // Remove 'add ' prefix
      addTodo(todoText);
    } else if (inputValue.toLowerCase().startsWith('delete ')) {
      const todoId = parseInt(inputValue.substring(7)); // Remove 'delete ' prefix
      if (!isNaN(todoId)) {
        deleteTodo(todoId);
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: \Deleted todo with ID: \.\, sender: 'bot' }
        ]);
      }
    } else if (inputValue.toLowerCase() === 'list' || inputValue.toLowerCase() === 'show') {
      if (todos.length === 0) {
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: 'Your todo list is empty.', sender: 'bot' }
        ]);
      } else {
        const todoList = todos.map(todo => \\. \\).join('\\n');
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: \Your todos:\\n\\, sender: 'bot' }
        ]);
      }
    } else {
      setChatMessages(prev => [
        ...prev,
        { id: prev.length + 1, text: 'I can help you manage your todos. Try commands like: "add buy groceries", "list", "delete 1"', sender: 'bot' }
      ]);
    }
    
    setInputValue('');
  };

  return (
    <div style={{ padding: '20px', maxWidth: '800px', margin: '0 auto' }}>
      <h1>Todo Chatbot</h1>
      
      <div style={{ marginBottom: '20px', padding: '10px', backgroundColor: '#f0f0f0', borderRadius: '5px' }}>
        <div style={{ height: '300px', overflowY: 'auto', marginBottom: '10px', backgroundColor: 'white', padding: '10px' }}>
          {chatMessages.map((msg) => (
            <div key={msg.id} style={{ 
              textAlign: msg.sender === 'user' ? 'right' : 'left', 
              marginBottom: '10px' 
            }}>
              <span style={{ 
                display: 'inline-block', 
                padding: '8px 12px', 
                borderRadius: '18px', 
                backgroundColor: msg.sender === 'user' ? '#007bff' : '#e9ecef',
                color: msg.sender === 'user' ? 'white' : '#333'
              }}>
                {msg.text}
              </span>
            </div>
          ))}
        </div>
        
        <div style={{ display: 'flex' }}>
          <input
            type="text"
            value={inputValue}
            onChange={(e) => setInputValue(e.target.value)}
            onKeyPress={(e) => e.key === 'Enter' && handleSendMessage()}
            placeholder="Type a command (e.g., 'add buy milk')"
            style={{ flex: 1, padding: '10px', marginRight: '10px', border: '1px solid #ccc', borderRadius: '4px' }}
          />
          <button 
            onClick={handleSendMessage}
            style={{ padding: '10px 20px', backgroundColor: '#007bff', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer' }}
          >
            Send
          </button>
        </div>
      </div>
      
      <div>
        <h2>Your Todos ({todos.length})</h2>
        <ul style={{ listStyleType: 'none', padding: 0 }}>
          {todos.map(todo => (
            <li key={todo.id} style={{ 
              display: 'flex', 
              justifyContent: 'space-between', 
              alignItems: 'center', 
              padding: '10px', 
              borderBottom: '1px solid #eee' 
            }}>
              <span>{todo.title}</span>
              <button 
                onClick={() => deleteTodo(todo.id)}
                style={{ padding: '5px 10px', backgroundColor: '#dc3545', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer' }}
              >
                Delete
              </button>
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}

export default App;
