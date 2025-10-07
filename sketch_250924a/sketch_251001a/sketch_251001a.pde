// プレイヤーの位置
float playerX;
float playerY;
float playerSpeed = 5;

// 弾の管理
ArrayList<Bullet> bullets = new ArrayList<Bullet>();

// 敵の管理
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
float enemySpeed = 2;
int enemySpawnTimer = 0;

void setup() {
  size(400, 600);
  playerX = width / 2;
  playerY = height - 50;
}

void draw() {
  background(0);

  // プレイヤー移動
  if (keyPressed) {
    if (keyCode == LEFT) {
      playerX -= playerSpeed;
    } else if (keyCode == RIGHT) {
      playerX += playerSpeed;
    }
  }
  playerX = constrain(playerX, 20, width-20);

  // プレイヤー描画
  fill(0, 0, 255);
  triangle(playerX-15, playerY+15, playerX+15, playerY+15, playerX, playerY-15);

  // 弾の更新と描画
  for (int i = bullets.size()-1; i >= 0; i--) {
    bullets.get(i).update();
    bullets.get(i).display();
    if (bullets.get(i).y < 0) bullets.remove(i);
  }

  // 敵生成
  enemySpawnTimer++;
  if (enemySpawnTimer > 60) { // 1秒に1体
    enemies.add(new Enemy(random(20, width-20), -20));
    enemySpawnTimer = 0;
  }

  // 敵更新と描画
  for (int i = enemies.size()-1; i >= 0; i--) {
    enemies.get(i).update();
    enemies.get(i).display();

    // 弾との衝突判定
    for (int j = bullets.size()-1; j >= 0; j--) {
      if (dist(bullets.get(j).x, bullets.get(j).y, enemies.get(i).x, enemies.get(i).y) < 15) {
        bullets.remove(j);
        enemies.remove(i);
        break;
      }
    }

    // 画面下に到達した敵
    if (i < enemies.size() && enemies.get(i).y > height) {
      enemies.remove(i);
    }
  }
}

// 弾を撃つ
void keyPressed() {
  if (key == ' ') {
    bullets.add(new Bullet(playerX, playerY-15));
  }
}

// 弾クラス
class Bullet {
  float x, y;
  float speed = 7;

  Bullet(float x, float y) {
    this.x = x;
    this.y = y;
  }

  void update() {
    y -= speed;
  }

  void display() {
    fill(255, 255, 0);
    ellipse(x, y, 5, 10);
  }
}

// 敵クラス
class Enemy {
  float x, y;

  Enemy(float x, float y) {
    this.x = x;
    this.y = y;
  }

  void update() {
    y += enemySpeed;
  }

  void display() {
    fill(255, 0, 0);
    ellipse(x, y, 30, 30);
  }
}
