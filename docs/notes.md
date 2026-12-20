
## ez text editor 
`ez` is a simple text editor inspired in `ed`.

I see a really [cool video](https://www.youtube.com/watch?v=MKmPyByntzA&t=655s) about a guy making it in `C` so I wanted to replicate (copy) in `zig`.

Right now it'll be just a port from `C` to `Zig` based on the YT video.
Later on maybe include more characteristics as said in the [manual](https://www.gnu.org/software/ed/manual/ed_manual.html).

The most important thing is that `ez` keeps a buffer and all work is saved to this buffer. 

---

The basic functionality the video implements is the following:
### invocation
ez [path] -- read file to buffer

### commands
- [num] --- go to line
- $ --- last line
- i --- insert text into the buffer before the current line.
- a --- appends text to the buffer after the current line.
- . --- stop edit (on a new line) exit input mode (i, a, c not implemented here).
- d --- delete the current line from the buffer.
- p --- prints the current line
- w file --- writes the buffer to a file.
- q --- quits `ez`.

It doesn't address the **line addressing** which affect the commands, **regular expressions**.

### limitations
Currently it only handles a fix number of lines and a fix number length for line.
