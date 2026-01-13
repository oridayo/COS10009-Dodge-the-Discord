require 'gosu'
require 'rubygems'

SCREEN_WIDTH = 800
SCREEN_HEIGHT = 640
PLAYER_DIM = 20
WINDOW = Gosu::Color.new(0xFFFFFFFF)
WINSTARTX = 150
WINSTARTY = 140
WINENDX = 650
WINENDY = 550

module Z
    BACKGROUND, PLAYER, ENTITY, UI = *1..4
end

class Player
    attr_accessor :colour, :score, :x, :y, :lives, :level
    def initialize()
        @colour = colour
        @score = 0
        @x = SCREEN_WIDTH / 2
        @y = SCREEN_HEIGHT / 2
        @lives = 11
        @level = 0
    end
end

class Object
    attr_accessor :image, :x, :y
    def initialize()
        @image = Gosu::Image.new("media/object1.png")
        @x = 180
        @y = rand(180..WINENDY)
    end
end

def draw_map
    title = "Score: #{@player.score} Lives: #{@player.lives} Level: #{@player.level}"
    @font.draw_markup(title, 100, 100, Z::UI, 1, 1, @background)
    title2 = "Reset"
    @font.draw_markup(title2, 600, 100, Z::UI, 1, 1, @background)
    #i tried draw_line but the lines are too narrow so i used draw_rect instead
    Gosu.draw_rect(150, 550, 500, 4, Gosu::Color::BLACK, Z::BACKGROUND, mode = :default)
    Gosu.draw_rect(650, 140, 4, 410, Gosu::Color::BLACK, Z::BACKGROUND, mode = :default)
    Gosu.draw_rect(150, 140, 500, 4, Gosu::Color::BLACK, Z::BACKGROUND, mode = :default)
    Gosu.draw_rect(150, 140, 4, 410, Gosu::Color::BLACK, Z::BACKGROUND, mode = :default)
end

def draw_background
    @bg = Gosu::Image.new("media/background.jpg")
    @bg.draw(0, 0, Z::BACKGROUND, 1, 1)
    Gosu.draw_rect(150, 140, 500, 410, @background, Z::BACKGROUND, mode = :default)
    draw_map
end

#player is represented as a red box
def draw_player(player)
    player.colour = Gosu::Color::RED
    Gosu.draw_rect(player.x, player.y, PLAYER_DIM, PLAYER_DIM, player.colour, Z::PLAYER, mode = :default)
end

#entities generated here
def draw_object (object)
    object.image.draw(object.x, object.y, Z::ENTITY)
end

def move_object (object)
    object.x += rand(1..3)
end

def destroy_object(player)
    @objects.reject! do |object|
        if object.x > WINENDX - PLAYER_DIM || object.y > WINENDY - PLAYER_DIM
            true
        elsif Gosu.distance(object.x, object.y, @player.x, @player.y) < 20
            song = Gosu::Sample.new("media/hit.mp3")
            song.play
            player.lives -= 1
            true
        else
            false
        end
    end
end

def update_level(player)
    player.score = (Gosu.milliseconds - @time_start) / 1000
    if player.level < 99
        player.level = player.score / 10 + 1
    end
end

def area_clicked(mouse_x, mouse_y)
    if (mouse_x > 590 && mouse_x < 660)
        if (mouse_y > 90 && mouse_y < 140)
            true
        end
    end
end

def start_button(mouse_x, mouse_y)
    if (mouse_x > 340 && mouse_x < 400)
        if (mouse_y > 570 && mouse_y < 600)
            true
        end
    end
end

def start_level(player)
    if start_button(mouse_x, mouse_y)
        @time_start = Gosu.milliseconds
        player.lives = 10
    end
end

def reset_level(player)
    if area_clicked(mouse_x, mouse_y)
        @objects.clear
        @time_start = Gosu.milliseconds
        player.lives = 10
    end
end

def draw_start
    title = "Dodge the Discord!"
    @bigfont.draw_markup(title, 200, 200, Z::UI, 1, 1, Gosu::Color::BLACK)
    title2 = "Press the START button to start"
    @font.draw_markup(title2, 200, 260, Z::UI, 1, 1, Gosu::Color::BLACK)
    title3 = "Start"
    @font.draw_markup(title3, 350, 570, Z::UI, 1, 1, @background)
end

def draw_end(player)
    title = "Your Score is: #{player.score}"
    @bigfont.draw_markup(title, 200, 200, Z::UI, 1, 1, Gosu::Color::BLACK)
    title2 = "Press the RESET button to restart"
    @font.draw_markup(title2, 200, 260, Z::UI, 1, 1, Gosu::Color::BLACK)
end

class CUSTOM < Gosu::Window
    def initialize
        super SCREEN_WIDTH, SCREEN_HEIGHT, false
        self.caption = "Custom Program"
        @background = WINDOW
        @player = Player.new()
        @font = Gosu::Font.new(20)
        @bigfont = Gosu::Font.new(50)
        @objects = Array.new()
        @time_start = 0
    end

    def update
        if button_down?(Gosu::KbUp)
            if (@player.y > 144)
                @player.y -= 3
            end
        end
        if button_down?(Gosu::KbLeft)
            if (@player.x > 154)
                @player.x -= 3
            end
        end
        if button_down?(Gosu::KbDown)
            if (@player.y < 550 - PLAYER_DIM)
                @player.y += 3
            end
        end
        if button_down?(Gosu::KbRight)
            if (@player.x < 650 - PLAYER_DIM)
                @player.x += 3
            end
        end
        if button_down?(Gosu::MsLeft)
            reset_level(@player)
            start_level(@player)
        end
        
        if @player.lives > 0 && @player.lives < 11
            if @player.level > 0
                if rand(100/@player.level) == 1
                    @objects.push(Object.new())
                end
            end

            @objects.each {|object| move_object(object)}

            #call upon GOSU window
            self.destroy_object(@player)
            update_level(@player)
        end
    end

    def draw
        draw_background
        draw_player(@player)
        if @player.lives == 11
            draw_start
        elsif @player.lives > 0
            @objects.each {|object| draw_object(object)}
        else
            draw_end(@player)
        end
    end
end

CUSTOM.new.show