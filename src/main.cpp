#include <glad/gl.h>
#include <SDL3/SDL.h>

#include <iostream>

#include <fstream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>
#include <algorithm>

std::string readTextFile(const std::string& path)
{
    std::ifstream file(path);

    if (!file)
    {
        throw std::runtime_error("Could not open shader: " + path);
    }

    std::ostringstream contents;
    contents << file.rdbuf();

    return contents.str();
}

GLuint compileShader(GLenum type, const std::string& source)
{
    GLuint shader = glCreateShader(type);

    const char* sourcePtr = source.c_str();
    glShaderSource(shader, 1, &sourcePtr, nullptr);
    glCompileShader(shader);

    GLint success = GL_FALSE;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &success);

    if (success != GL_TRUE)
    {
        GLint logLength = 0;
        glGetShaderiv(shader, GL_INFO_LOG_LENGTH, &logLength);

        std::vector<char> log(
            static_cast<std::size_t>(std::max(logLength, 1))
        );

        glGetShaderInfoLog(
            shader,
            static_cast<GLsizei>(log.size()),
            nullptr,
            log.data()
        );

        std::cerr << "Shader compilation failed:\n"
                  << log.data() << '\n';

        glDeleteShader(shader);
        return 0;
    }

    return shader;
}

GLuint createShaderProgram(
    const std::string& vertexSource,
    const std::string& fragmentSource)
{
    GLuint vertexShader = compileShader(
        GL_VERTEX_SHADER,
        vertexSource
    );

    if (vertexShader == 0)
        return 0;

    GLuint fragmentShader = compileShader(
        GL_FRAGMENT_SHADER,
        fragmentSource
    );

    if (fragmentShader == 0)
    {
        glDeleteShader(vertexShader);
        return 0;
    }

    GLuint program = glCreateProgram();

    glAttachShader(program, vertexShader);
    glAttachShader(program, fragmentShader);
    glLinkProgram(program);

    GLint success = GL_FALSE;
    glGetProgramiv(program, GL_LINK_STATUS, &success);

    glDeleteShader(vertexShader);
    glDeleteShader(fragmentShader);

    if (success != GL_TRUE)
    {
        GLint logLength = 0;
        glGetProgramiv(program, GL_INFO_LOG_LENGTH, &logLength);

        std::vector<char> log(
            static_cast<std::size_t>(std::max(logLength, 1))
        );

        glGetProgramInfoLog(
            program,
            static_cast<GLsizei>(log.size()),
            nullptr,
            log.data()
        );

        std::cerr << "Shader linking failed:\n"
                  << log.data() << '\n';

        glDeleteProgram(program);
        return 0;
    }

    return program;
}

int main()
{
    if (!SDL_Init(SDL_INIT_VIDEO))
    {
        std::cerr << "SDL initialization failed: "
                  << SDL_GetError() << '\n';
        return 1;
    }

    // Request an OpenGL 4.1 Core Profile context.
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 4);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 1);
    SDL_GL_SetAttribute(
        SDL_GL_CONTEXT_PROFILE_MASK,
        SDL_GL_CONTEXT_PROFILE_CORE
    );

    SDL_Window* window = SDL_CreateWindow(
        "Circular Motion",
        1280,
        720,
        SDL_WINDOW_OPENGL | SDL_WINDOW_RESIZABLE
    );

    if (window == nullptr)
    {
        std::cerr << "Window creation failed: "
                  << SDL_GetError() << '\n';

        SDL_Quit();
        return 1;
    }

    SDL_GLContext gl_context = SDL_GL_CreateContext(window);

    if (gl_context == nullptr)
    {
        std::cerr << "OpenGL context creation failed: "
                  << SDL_GetError() << '\n';

        SDL_DestroyWindow(window);
        SDL_Quit();
        return 1;
    }




    int version = gladLoadGL(
    (GLADloadfunc)SDL_GL_GetProcAddress
    );

    if (version == 0)
    {
        std::cerr << "Failed to initialize GLAD\n";

        SDL_GL_DestroyContext(gl_context);
        SDL_DestroyWindow(window);
        SDL_Quit();

        return 1;
    }

    std::cout << "OpenGL version: "
            << reinterpret_cast<const char*>(glGetString(GL_VERSION))
            << '\n';

    std::cout << "Loaded OpenGL "
            << GLAD_VERSION_MAJOR(version) << "."
            << GLAD_VERSION_MINOR(version) << '\n';

    SDL_GL_SetSwapInterval(1);

    bool running = true;

    while (running)
    {
        SDL_Event event;

        while (SDL_PollEvent(&event))
        {
            if (event.type == SDL_EVENT_QUIT)
            {
                running = false;
            }

            if (event.type == SDL_EVENT_KEY_DOWN &&
                event.key.key == SDLK_ESCAPE)
            {
                running = false;
            }
        }

        int pixel_width = 0;
        int pixel_height = 0;

        SDL_GetWindowSizeInPixels(
            window,
            &pixel_width,
            &pixel_height
        );

        glViewport(0, 0, pixel_width, pixel_height);

        glClearColor(0.12f, 0.12f, 0.15f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT);

        SDL_GL_SwapWindow(window);

    }

    SDL_GL_DestroyContext(gl_context);
    SDL_DestroyWindow(window);
    SDL_Quit();

    return 0;
}
