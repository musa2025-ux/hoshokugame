// Simple Dodge & Collect Game for Processing
// Controls: Arrow keys (or WASD)
// Objective: Collect coins, avoid enemies. Score increases with coins. Lose life when hit.
// Press R to restart after Game Over.

Player player;
ArrayList<Enemy> enemies;
ArrayList<Coin> coins;

int score = 0;
int level = 1;
int spawnTimer = 0;
int spawnInterval = 240; // frames
boolean gameOver = false;
PFont f;

void setup() {
  size(800, 600);
  smooth();
  f = createFont("Arial", 18, true);
  resetGame();
}

void resetGame() {
  player = new Player(width/2, height/2, 20);
  enemies = new ArrayList<Enemy>();
  coins = new ArrayList<Coin>();
  score = 0;
  level = 1;
  spawnTimer = 0;
  spawnInterval = 240;
  gameOver = false;
  // spawn a few coins
  for (int i=0; i<6; i++) coins.add(new Coin(random(30, width-30), random(30, height-30)));
  // initial enemy
  enemies.add(new Enemy(randomEdge(), randomEdge(), 16 + level*2));
}

void draw() {
  background(30, 35, 45);
  // HUD
  displayHUD();

  if (gameOver) {
    drawGameOver();
    return;
  }

  // Update and display coins
  for (int i = coins.size()-1; i >= 0; i--) {
    Coin c = coins.get(i);
    c.display();
    if (c.collidesWith(player)) {
      coins.remove(i);
      score += 10;
      // spawn a new coin
      coins.add(new Coin(random(30, width-30), random(30, height-30)));
      // level up every 100 points
      if (score % 100 == 0) {
        level++;
        spawnInterval = max(60, spawnInterval - 20); // faster spawn
      }
    }
  }

  // Enemies behavior
  for (int i = enemies.size()-1; i >= 0; i--) {
    Enemy e = enemies.get(i);
    e.update(player);
    e.display();
    if (e.hits(player)) {
      // hurt player
      player.hit();
      // knockback effect
      e.knockbackFrom(player);
      if (player.lives <= 0) {
        gameOver = true;
      }
    }
  }

  // player
  player.update();
  player.display();

  // spawn enemies over time
  spawnTimer++;
  if (spawnTimer >= spawnInterval) {
    spawnTimer = 0;
    enemies.add(new Enemy(randomEdge(), randomEdge(), 12 + level*2));
    // occasionally give a faster enemy
    if (random(1) < 0.2) enemies.get(enemies.size()-1).speed *= 1.5;
  }

  // subtle difficulty: occasionally add extra coin when many enemies
  if (enemies.size() > 6 && random(1) < 0.004) {
    coins.add(new Coin(random(30, width-30), random(30, height-30)));
  }
}

void displayHUD() {
  fill(255);
  textFont(f);
  textAlign(LEFT, TOP);
  text("Score: " + score, 8, 8);
  text("Level: " + level, 8, 30);
  text("Lives: " + player.lives, 8, 52);

  // simple progress bar for spawn speed
  float pct = map(spawnInterval, 60, 300, 1, 0);
  stroke(100);
  noFill();
  rect(width-160, 10, 150, 16);
  noStroke();
  fill(80, 200, 120);
  rect(width-160, 10, 150*pct, 16);
  fill(255);
  textAlign(RIGHT, TOP);
  text("Danger", width-10, 8);
}

void drawGameOver() {
  fill(0, 180);
  rect(0, 0, width, height);
  textAlign(CENTER, CENTER);
  fill(255, 220, 30);
  textSize(48);
  text("GAME OVER", width/2, height/2 - 60);
  textSize(20);
  fill(255);
  text("Score: " + score, width/2, height/2 - 20);
  text("Press R to restart", width/2, height/2 + 30);
  text("Use arrows or WASD to move", width/2, height/2 + 70);
}

float randomEdge() {
  // spawn near an edge (outside somewhat)
  int side = int(random(4));
  if (side == 0) return random(-20, width+20); // x, will choose y later
  if (side == 1) return random(-20, width+20);
  if (side == 2) return random(-20, width+20);
  return random(-20, width+20); // fallback
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    resetGame();
  }
  // pass to player
  player.keyPressed();
}

void keyReleased() {
  player.keyReleased();
}

// ------------------- Player class -------------------
class Player {
  PVector pos;
  PVector vel;
  float radius;
  int lives;
  float speed;
  boolean up, down, left, right;

  Player(float x, float y, float r) {
    pos = new PVector(x, y);
    vel = new PVector();
    radius = r;
    lives = 3;
    speed = 3.6;
  }

  void update() {
    PVector desired = new PVector(0,0);
    if (up || key == 'w' || key == 'W') desired.y -= 1;
    if (down || key == 's' || key == 'S') desired.y += 1;
    if (left || key == 'a' || key == 'A') desired.x -= 1;
    if (right || key == 'd' || key == 'D') desired.x += 1;

    if (desired.mag() > 0) {
      desired.normalize();
      desired.mult(speed);
    }
    // smooth movement
    vel.lerp(desired, 0.25);
    pos.add(vel);

    // keep inside the screen
    pos.x = constrain(pos.x, radius, width - radius);
    pos.y = constrain(pos.y, radius, height - radius);
  }

  void display() {
    pushMatrix();
    translate(pos.x, pos.y);
    noStroke();
    fill(60, 180, 220);
    ellipse(0, 0, radius*2, radius*2);
    // eyes
    fill(255);
    ellipse(-radius/3, -radius/6, radius/3, radius/3);
    ellipse(radius/3, -radius/6, radius/3, radius/3);
    // pupils
    fill(20);
    ellipse(-radius/3, -radius/6, radius/6, radius/6);
    ellipse(radius/3, -radius/6, radius/6, radius/6);
    popMatrix();
  }

  void keyPressed() {
    if (keyCode == UP || key == 'w' || key == 'W') up = true;
    if (keyCode == DOWN || key == 's' || key == 'S') down = true;
    if (keyCode == LEFT || key == 'a' || key == 'A') left = true;
    if (keyCode == RIGHT || key == 'd' || key == 'D') right = true;
  }

  void keyReleased() {
    if (keyCode == UP || key == 'w' || key == 'W') up = false;
    if (keyCode == DOWN || key == 's' || key == 'S') down = false;
    if (keyCode == LEFT || key == 'a' || key == 'A') left = false;
    if (keyCode == RIGHT || key == 'd' || key == 'D') right = false;
  }

  void hit() {
    lives--;
    // small flash and push player to center
    pos.x = constrain(pos.x + random(-40, 40), radius, width - radius);
    pos.y = constrain(pos.y + random(-40, 40), radius, height - radius);
    // reduce score a bit as penalty
    score = max(0, score - 15);
    // screen shake could be added
  }
}
// ------------------- Enemy class -------------------
class Enemy {
  PVector pos;
  PVector vel;
  float radius;
  float speed;
  float maxSpeed;
  float wanderOff;

  Enemy(float x, float y, float r) {
    pos = new PVector(x, y);
    // ensure initial position is within screen bounds
    pos.x = constrain(pos.x, -40, width+40);
    pos.y = constrain(pos.y, -40, height+40);
    vel = PVector.random2D();
    radius = r;
    speed = 1.0 + random(0.5, 1.2);
    maxSpeed = 2.4 + random(0, 1.2);
    wanderOff = random(0.6, 1.8);
  }

  void update(Player target) {
    // basic chase with slight wander
    PVector toPlayer = PVector.sub(target.pos, pos);
    float d = toPlayer.mag();
    toPlayer.normalize();

    // if far, chase; if close, more aggressive
    float chaseFactor = map(d, 0, width, 0.8, 0.35);
    PVector desired = toPlayer.mult(map(d, 0, 400, maxSpeed, speed));

    // add a wander component so movement is less linear
    PVector wander = PVector.random2D();
    wander.mult(wanderOff);

    desired.add(wander);
    vel.lerp(desired, 0.02);
    vel.limit(maxSpeed);
    pos.add(vel);

    // stay on screen (wrap-around feel)
    if (pos.x < -40) pos.x = width+40;
    if (pos.x > width+40) pos.x = -40;
    if (pos.y < -40) pos.y = height+40;
    if (pos.y > height+40) pos.y = -40;
  }

  void display() {
    pushMatrix();
    translate(pos.x, pos.y);
    float s = radius;
    noStroke();
    fill(220, 80, 80);
    ellipse(0, 0, s*2, s*2);
    // angry eyes
    fill(0);
    ellipse(-s/3, -s/6, s/3, s/3);
    ellipse(s/3, -s/6, s/3, s/3);
    popMatrix();
  }

  boolean hits(Player p) {
    float distSq = sq(pos.x - p.pos.x) + sq(pos.y - p.pos.y);
    float minDist = (radius + p.radius) * 0.9; // slightly forgiving
    return distSq < sq(minDist);
  }

  void knockbackFrom(Player p) {
    PVector away = PVector.sub(pos, p.pos);
    if (away.mag() == 0) away = PVector.random2D();
    away.normalize();
    away.mult(40);
    pos.add(away);
    // small speed boost away momentarily
    vel.add(away.mult(0.05));
  }
}
// ------------------- Coin class -------------------
class Coin {
  PVector pos;
  float radius;
  float wobble;

  Coin(float x, float y) {
    pos = new PVector(x, y);
    radius = random(8, 14);
    wobble = random(0, TWO_PI);
  }

  void display() {
    wobble += 0.06;
    pushMatrix();
    translate(pos.x, pos.y);
    float s = radius + sin(wobble) * 2;
    noStroke();
    fill(255, 220, 60);
    ellipse(0, 0, s*2, s*2);
    fill(255, 240, 150);
    ellipse(0, 0, s*1.1, s*1.1);
    popMatrix();
  }

  boolean collidesWith(Player p) {
    float distSq = sq(pos.x - p.pos.x) + sq(pos.y - p.pos.y);
    return distSq < sq(radius + p.radius*0.7);
  }
}
