local logo = "suika_logo.png"

SMODS.Atlas {
    key = "balatro",
    path = logo,
    px = 333,
    py = 216,
    prefix_config = { key = false }
}

--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++--
-- DISPLAY VERSION ON MAIN MENU
--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++--

local gameMainMenuRef = Game.main_menu
function Game:main_menu(change_context)
    gameMainMenuRef(self, change_context)
    UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = {
                align = "cm",
                colour = {
                    G.C.UI.TRANSPARENT_DARK[1],
                    G.C.UI.TRANSPARENT_DARK[2],
                    G.C.UI.TRANSPARENT_DARK[3],
                    G.C.UI.TRANSPARENT_DARK[4] * 2
                }
            },
            nodes = {
                {
                    n = G.UIT.T,
                    config = {
                        scale = 0.5,
                        text = tostring('Suikalatro '..SMODS.Mods.suikalatro.version..' (DEMO)'), -- title screen version
                        colour = G.C.UI.TEXT_LIGHT
                    }
                }
            }
        },
        config = {
            align = "tmi",
            bond = "Weak",
            offset = {
                x = 0,
                y = 0
            },
            major = G.ROOM_ATTACH
        }
    })
end

--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++--
-- PIXEL TO GAME UNITS TRANSFORM FUNCTIONS
--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++--

-- Transform pixels into game units (code from the Hot Potato mod's Plinko minigame) 
function to_game_units(val)
    return val / (G.TILESCALE*G.TILESIZE)
end

function to_pixels(val)
    return val * (G.TILESCALE*G.TILESIZE)
end

local function t_x(x)
    return to_pixels(
        -- offset 0,0 to be relative to the center of the screen, then transform x from pixels to screen units
        to_game_units(SuikaLatro.screen_w/2) + SuikaLatro.world_T.x + x / SuikaLatro.world_width * SuikaLatro.world_T.w
    )
end

function t_y(y)
    -- same as above
    return to_pixels(to_game_units(SuikaLatro.screen_h/2) + SuikaLatro.world_T.y + y / SuikaLatro.world_height * SuikaLatro.world_T.h)
end

local function t_r(r)
    return to_pixels(r / SuikaLatro.world_height * SuikaLatro.world_T.h)
end

local function p_to_pixels(x, y)
    return t_x(x), t_y(y)
end

local function poly_to_pixels(x1, y1, x2, y2, x3, y3, x4, y4)
    return t_x(x1), t_y(y1), t_x(x2), t_y(y2), t_x(x3), t_y(y3), t_x(x4), t_y(y4)
end

--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++--
-- DRAWING (fake main menu balls)
--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++--

local stencil_x = 0
local stencil_y = 0
local stencil_size = 1

local function stencil_func()
    love.graphics.circle("fill", stencil_x, stencil_y, t_r(stencil_size))
end

function SuikaLatro.f.draw_ball_main_menu(ball)
    
    local x_pos = ball.pos.x
    local y_pos = ball.pos.y
    local size = ball.size
    local id = ball.id
    local suit = ball.suit
    local front = ball.enhancement
    local seal = ball.seal
    local edition = ball.edition

    -- main ball body
    local color = G.C.SUITS[suit]
    if front == 'm_stone' then
        color = G.C.GREY
    end

    local x, y = p_to_pixels(x_pos, y_pos)
    
    love.graphics.setColor(color)
    love.graphics.circle("fill", x, y, t_r(size + 1))
    love.graphics.setColor(darken(lighten(G.C.SUITS[suit], 1), 0))
    love.graphics.circle("fill", x, y, t_r(size - 2))
    love.graphics.setColor(1, 1, 1, front == 'c_base' and 0.25 or front == 'm_mult' and 0.4 or front == 'm_wild' and 0.6 or 0.75)
    if front == 'm_stone' then
        love.graphics.draw(suika_fronts.m_stone, x, y, 0, t_r(size/24), t_r(size/24), 18, 18)
    else
        love.graphics.draw(suika_fronts[suit][front], x, y, 0, t_r(size/24), t_r(size/24), 18, 18)
    end

    -- editions
    if edition and suika_editions[edition] then
        love.graphics.setColor(1, 1, 1)
        local old_blend_mode = love.graphics.getBlendMode()
        stencil_x, stencil_y, stencil_size = x, y, size
        love.graphics.stencil(stencil_func, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        love.graphics.setBlendMode("multiply", "premultiplied")
        love.graphics.draw(suika_editions[edition], x, y, 0, t_r(size/100), t_r(size/100), 136.5, 183)
        love.graphics.setBlendMode(old_blend_mode)
        love.graphics.setStencilTest()
    end

    -- seals
    if seal and suika_seals[seal] then
        love.graphics.setColor(1,1,1,1)
        love.graphics.draw(suika_seals[seal], x, y, 0, t_r(size/40), t_r(size/40), 46, 46)
    end

    -- rank text
    if front ~= 'm_stone' then
        love.graphics.setColor(darken(color, 0.4))
        local rank = tostring(id)
        if rank == "11" then rank = "J"
        elseif rank == "12" then rank = "Q"
        elseif rank == "13" then rank = "K"
        elseif rank == "14" then rank = "A" end
        love.graphics.printf(rank, x, y, 200, "center", 0, t_r(size/20), t_r(size/20), 99, 10.5)
    end

end

function SuikaLatro.f.draw_main_menu()
    SuikaLatro.screen_w, SuikaLatro.screen_h = love.window.getMode()
    love.graphics.setDefaultFilter('nearest', 'nearest')
    for k, v in ipairs(SuikaLatro.fake_balls) do --fallen balls
        SuikaLatro.f.draw_ball_main_menu(v)
    end
end

FakeBall = Object:extend()

function FakeBall:init(pos, vel, modifiers)
    self.pos = { x = pos.x , y = pos.y }
    self.vel = { x = vel.x , y = vel.y }
    self.id = pseudorandom_element({2,3,4,5,6,7,8,9,10})
    self.suit = pseudorandom_element({'Spades', 'Clubs', 'Diamonds', 'Hearts'})
    self.enhancement = modifiers.enhancement or 'c_base'
    self.edition = modifiers.edition or nil
    self.seal = modifiers.seal or nil
    self.size = get_size(self.id, self.enhancement == 'm_stone')
end

function SuikaLatro.f.update_main_menu(dt)
    if math.random() < 2*dt then
        table.insert(SuikaLatro.fake_balls, FakeBall({x = 1000-2000*math.random(), y = -2500}, {x = 0, y = 10-20*math.random()}, {}))
    end
    local y_accel = 90
    for k, v in ipairs(SuikaLatro.fake_balls) do
        v.pos.x = v.pos.x + v.vel.x * dt
        v.pos.y = v.pos.y + v.vel.y * dt
        v.vel.y = v.vel.y + y_accel * dt
        if v.pos.y > t_y(SuikaLatro.screen_h * 1.1) then
            table.remove(SuikaLatro.fake_balls, k)
        end
    end
end
        