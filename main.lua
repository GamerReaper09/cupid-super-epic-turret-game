local cupid = require("cupid")
local player = {x = 400, y = 300, speed = 100, size = 24}
local bullets = {}
local removeBullets = {}
local images = {}
local mouseHelper = {}

function love.load()
  cupid.input.bind("shoot",{"mouse:1"})
  love.graphics.setDefaultFilter("nearest","nearest")
  images.player = love.graphics.newImage("sprites/player.png")

  -- Runs once when the game starts.

end
local function drawSprite(image,box,rotation)
  rotation = rotation or 0
  local scaleX = box.size / image:getWidth()
  local scaleY = box.size / image:getHeight()
  love.graphics.draw(image,box.size,box.size,rotation,scaleX,scaleY,30,30)
end

local function fire()
  local bullet = {x = player.x, y = player.y, speed = 200, size = 10, dx = math.cos(mouseHelper.angle), dy = math.sin(mouseHelper.angle)}
  table.insert(bullets, bullet)
end

function love.update(dt)
  -- Runs every frame. dt is the time since the last frame, in seconds.
  cupid.update(dt)
  mouseHelper.dx = love.mouse.getX() - (player.x)
  mouseHelper.dy = love.mouse.getY() - (player.y)
  mouseHelper.angle = math.atan2(mouseHelper.dy,mouseHelper.dx)
  if cupid.input.pressed("shoot") then fire() end
  if love.keyboard.isDown("escape") then love.event.quit() end
  player.x = math.max(player.size,math.min(player.x + cupid.input.axis("left","right") * player.speed * dt,800-player.size))
  player.y = math.max(player.size,math.min(player.y + cupid.input.axis("up","down") * player.speed * dt,600-player.size))
  for i, bullet in ipairs(bullets) do
    bullet.x = bullet.x + bullet.dx * bullet.speed * dt
    bullet.y = bullet.y + bullet.dy * bullet.speed * dt
    if not (bullet.x < 810 and bullet.x > -10 and bullet.y < 610 and bullet.y > -10) then table.insert(removeBullets,i) end
  end
  for _,i in ipairs(removeBullets) do
    table.remove(bullets,i)
  end
  removeBullets = {}
end

function love.draw()
  -- Runs every frame after update. Draw everything here.
  love.graphics.setColor(0.91, 0.29, 0.6)
  for i, bullet in ipairs(bullets) do
    love.graphics.circle("fill",bullet.x,bullet.y,bullet.size)
  end
  --drawSprite(images.player,player,mouseHelper.angle)
  love.graphics.circle("fill",player.x,player.y,player.size)
end


