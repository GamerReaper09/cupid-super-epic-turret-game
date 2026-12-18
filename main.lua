local cupid = require("cupid")
local player = {x = 400, y = 300, speed = 100, size = 90}
local bullets = {}
local removeBullets = {}
local images = {}
local mouseHelper = {dx = nil, dy = nil, angle = nil}
local enemies = {}
running = true

function love.load()
  cupid.input.bind("shoot",{"mouse:1"})
  love.graphics.setDefaultFilter("nearest","nearest")
  images.player = love.graphics.newImage("sprites/player.png")
  images.crosshair = love.graphics.newImage("sprites/crosshair.png")
  images.bullet = love.graphics.newImage("sprites/bullet.png")
  love.mouse.setVisible(false)
end

-- Sprite helper function
local function drawSprite(image,box,rotation)
  rotation = rotation or 0
  local scaleX = box.size / image:getWidth()
  local scaleY = box.size / image:getHeight()
  love.graphics.draw(image,box.x,box.y,rotation,scaleX,scaleY,image:getWidth()/2,image:getHeight()/2)
end

-- Bullet creation logic
local function fire()
  dx = math.cos(mouseHelper.angle)
  dy = math.sin(mouseHelper.angle)
  local bullet = {x = player.x+player.size/2*dx, y = player.y+player.size/2*dy, speed = 200, size = 10, dx = dx, dy = dy, angle = mouseHelper.angle}
  table.insert(bullets, bullet)
end

local function spawnEnemy()
  local enemy = {x = math.random(100,700), y = math.random(100,500), speed = 80, size = 20}
  table.insert(enemies,enemy)
end

function love.update(dt)
  -- Runs every frame. dt is the time since the last frame, in seconds.
  if running == true then
    cupid.update(dt)
    mouseHelper.dx = love.mouse.getX() - (player.x)
    mouseHelper.dy = love.mouse.getY() - (player.y)
    mouseHelper.angle = math.atan2(mouseHelper.dy,mouseHelper.dx)

    -- Player logic
    if love.keyboard.isDown("escape") then love.event.quit() end
    player.x = math.max(player.size/2,math.min(player.x + cupid.input.axis("left","right") * player.speed * dt,800-player.size/2))
    player.y = math.max(player.size/2,math.min(player.y + cupid.input.axis("up","down") * player.speed * dt,600-player.size/2))

    -- Bullet logic
    for i, bullet in ipairs(bullets) do
      bullet.x = bullet.x + bullet.dx * bullet.speed * dt
      bullet.y = bullet.y + bullet.dy * bullet.speed * dt
      if not (bullet.x < 810 and bullet.x > -10 and bullet.y < 610 and bullet.y > -10) then table.insert(removeBullets,i) end
      for ei, enemy in ipairs(enemies) do
        local distance = (bullet.x - enemy.x)^2+(bullet.y-enemy.y)^2
        if distance < (enemy.size + bullet.size-2)^2 then
          table.insert(removeBullets,i)
        end
      end
    end

    for _,i in ipairs(removeBullets) do
      table.remove(bullets,i)
    end
    if cupid.input.pressed("shoot") then fire() end
    removeBullets = {}

    -- Enemy logic
    for i, enemy in ipairs(enemies) do
      local dx = player.x - enemy.x
      local dy = player.y - enemy.y
      local distance = math.sqrt(dx^2+dy^2)
      local nx = dx/distance
      local ny = dy/distance
      enemy.x = enemy.x + enemy.speed * nx * dt
      enemy.y = enemy.y + enemy.speed * ny * dt
    end
  end
  if #enemies < 3 then
    spawnEnemy()
  end
end

function love.draw()
  -- Runs every frame after update. Draw everything here.
  love.graphics.setColor(0.91, 0.29, 0.6)
  love.graphics.rectangle("line",16,16,768,568)

  love.graphics.setColor(1,1,1)
  -- Bullets rendering
  for i, bullet in ipairs(bullets) do
    drawSprite(images.bullet,{x=bullet.x,y=bullet.y,size=20},bullet.angle)
  end

  -- Player rendering
  drawSprite(images.player,player,mouseHelper.angle)


  -- Enemy rendering
  for i, enemy in ipairs(enemies) do
    love.graphics.circle("fill",enemy.x,enemy.y,enemy.size)
  end


  -- Crosshair
  drawSprite(images.crosshair,{size = 40, x = love.mouse.getX(), y = love.mouse.getY()})

  -- Debugging purposes
  love.graphics.setColor(0.2,1,0.2)
  love.graphics.circle("fill",player.x,player.y,2)
  --love.graphics.rectangle("fill",player.x-player.size/2,player.y-player.size/2,player.size,player.size)
end


