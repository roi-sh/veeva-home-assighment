package works.buddy.samples;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class WorksWithHerokuServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html");
        response.setStatus(HttpServletResponse.SC_OK); // Explicit 200 status
        PrintWriter writer = response.getWriter();
        writer.println("<html><body>");
        writer.println("<h1>Buddy Works with Heroku</h1>");
        writer.println("</body></html>");
        writer.close();
    }
}