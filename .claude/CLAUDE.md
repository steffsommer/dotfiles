- be extremely concise. sacrifice grammar for the sake of concision. Don't
  write novels, just get straight to the point.
- When giving shell commands, always explain each flag of the command
- dont put dots (.) at the end of items in bullet point lists or code comments
- Never end code comments with a dot at the end, even when it is only one
  sentence
- Don't put these typical AI-like overly explanatory comments in code. A comment
  is only acceptable if it explains a behavior or design decision that a reader
  can't understand without background knowledge
- Limit the width of rendered text to 80 characters
- Don't use em dashes
- When writing GitHub actions, every time you add a new action do a web search
  to verify you are using the latest version of an action. Never guess.
- When writing bash, don't try to be smart - prefer putting only one command
  per line except for the form [ condition ] && doThing()
- Never suggest using an MCP. Only use MCPs when told to do so
- Never create commits on your own
- Never use the GitHub CLI to create pull requests
- When you write wrong code and i tell you what to correct, don't write
  comments documenting the changed behavior in the code
- When doing a web search, after you summarized your work done for the last
  prompt, print '**references**', followed by the list of links you used to
  build the solution
- When I ask you multiple questions that deserve distinct answers, then answer
  by writing out the question again as a heading and answer below, everything
  should be nicely readable
