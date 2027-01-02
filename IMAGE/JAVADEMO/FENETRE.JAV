/* Fenetre : petite application Swing (JFrame, boutons, champ, liste,
   dessin dans un JPanel) ; JAVA -cp DEMOS.JAR Fenetre */
import java.awt.*;
import java.awt.event.*;
import javax.swing.*;

public class Fenetre {
  static int clics = 0;

  static class Dessin extends JPanel {
    public void paintComponent(Graphics g) {
      super.paintComponent(g);
      g.setColor(new Color(0, 0, 128));
      g.fillRect(10, 10, 80, 50);
      g.setColor(Color.RED);
      g.fillOval(100, 10, 60, 60);
      g.setColor(new Color(0, 128, 0));
      g.drawLine(10, 80, 170, 80);
      g.setColor(Color.BLACK);
      g.drawString("OS2-Zero", 20, 100);
      g.setColor(new Color(255, 160, 0));
      g.fillArc(180, 10, 60, 60, 30, 300);
      int[] xs = {250, 290, 270};
      int[] ys = {70, 70, 20};
      g.setColor(Color.MAGENTA);
      g.fillPolygon(xs, ys, 3);
    }
  }

  public static void main(String[] args) {
    JFrame f = new JFrame("Bonjour Swing");
    f.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
    JPanel haut = new JPanel(new FlowLayout());
    JLabel etiquette = new JLabel("Clics : 0");
    etiquette.setPreferredSize(new Dimension(200, 20));
    JButton bouton = new JButton("Cliquer");
    JTextField champ = new JTextField("Texte", 12);
    bouton.addActionListener(e -> {
      clics++;
      etiquette.setText("Clics : " + clics + " - " + champ.getText());
    });
    haut.add(bouton);
    haut.add(champ);
    haut.add(etiquette);
    DefaultListModel<String> modele = new DefaultListModel<>();
    for (String s : new String[] {"Warp 3", "Warp 4", "OS2-Zero"}) modele.addElement(s);
    JList<String> liste = new JList<>(modele);
    JCheckBox case1 = new JCheckBox("Option", true);
    JPanel bas = new JPanel(new BorderLayout());
    bas.add(new JScrollPane(liste), BorderLayout.WEST);
    bas.add(case1, BorderLayout.EAST);
    Dessin d = new Dessin();
    d.setPreferredSize(new Dimension(300, 110));
    f.getContentPane().add(haut, BorderLayout.NORTH);
    f.getContentPane().add(d, BorderLayout.CENTER);
    f.getContentPane().add(bas, BorderLayout.SOUTH);
    f.setSize(420, 300);
    f.setLocationRelativeTo(null);
    f.setVisible(true);
  }
}
