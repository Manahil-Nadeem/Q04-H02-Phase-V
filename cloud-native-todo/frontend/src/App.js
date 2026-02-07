import React, { useState, useEffect } from 'react';
import './App.css';

function App() {
  const [todos, setTodos] = useState([]);
  const [inputValue, setInputValue] = useState('');
  const [chatMessages, setChatMessages] = useState([
    { id: 1, text: 'Hello! I\'m your Todo Chatbot. Type a todo to add it.', sender: 'bot' }
  ]);
  
  const BACKEND_URL = process.env.REACT_APP_BACKEND_URL || 'http://localhost:5000';

  useEffect(() => {
    fetchTodos();
  }, []);

  const fetchTodos = async () => {
    try {
      const response = await fetch(`${BACKEND_URL}/api/todos`);
      const data = await response.json();
      setTodos(data);
    } catch (error) {
      console.error('Error fetching todos:', error);
    }
  };

  const addTodo = async (text) => {
    try {
      const response = await fetch(`${BACKEND_URL}/api/todos`, {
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
        { id: prev.length + 1, text: `Added: "${text}" to your todo list.`, sender: 'bot' }
      ]);
    } catch (error) {
      console.error('Error adding todo:', error);
    }
  };

  const deleteTodo = async (id) => {
    try {
      await fetch(`${BACKEND_URL}/api/todos/${id}`, {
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
          { id: prev.length + 1, text: `Deleted todo with ID: ${todoId}.`, sender: 'bot' }
        ]);
      }
    } else if (inputValue.toLowerCase() === 'list' || inputValue.toLowerCase() === 'show') {
      if (todos.length === 0) {
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: 'Your todo list is empty.', sender: 'bot' }
        ]);
      } else {
        const todoList = todos.map(todo => `${todo.id}. ${todo.title}`).join('\n');
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: `Your todos:\n${todoList}`, sender: 'bot' }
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
    <div className="App">
      <header className="App-header">
        <h1>Todo Chatbot</h1>
      </header>
      
      <main className="App-main">
        <div className="chat-container">
          <div className="chat-messages">
            {chatMessages.map((msg) => (
              <div key={msg.id} className={`message ${msg.sender}-message`}>
                <span>{msg.text}</span>
              </div>
            ))}
          </div>
          
          <div className="chat-input">
            <input
              type="text"
              value={inputValue}
              onChange={(e) => setInputValue(e.target.value)}
              onKeyPress={(e) => e.key === 'Enter' && handleSendMessage()}
              placeholder="Type a command (e.g., 'add buy milk')"
            />
            <button onClick={handleSendMessage}>Send</button>
          </div>
        </div>
        
        <div className="todo-list">
          <h2>Your Todos ({todos.length})</h2>
          <ul>
            {todos.map(todo => (
              <li key={todo.id}>
                <span>{todo.title}</span>
                <button onClick={() => deleteTodo(todo.id)}>Delete</button>
              </li>
            ))}
          </ul>
        </div>
      </main>
    </div>
  );
}

export default App;